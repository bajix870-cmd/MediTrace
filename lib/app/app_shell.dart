import 'package:flutter/material.dart';
import 'package:medi_trace/core/auth/user_role.dart';

import '../core/widgets/medi_trace_logo.dart';
import '../core/theme/theme_controller.dart';
import '../core/auth/auth_controller.dart';
import '../core/auth/auth_guard.dart';
import '../core/theme/app_colors.dart';

import '../features/authentication/presentation/screens/account_screen.dart';
import '../features/authentication/presentation/screens/login_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../features/patients/presentation/screens/patients_screen.dart';
import '../features/medications/presentation/screens/medications_screen.dart';
import '../features/medication_orders/presentation/screens/medication_orders_screen.dart';
import '../features/authentication/data/mock_auth_service.dart';
import '../features/authentication/presentation/screens/users_permissions_screen.dart';
import '../features/medication_tracking/presentation/screens/medication_tracking_screen.dart';
import '../features/history/presentation/screens/history_screen.dart';
import '../features/wristbands/presentation/screens/wristbands_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final AuthController _authController = AuthController.instance;

  int _selectedIndex = 0;

  /// My Account opens inside the shell (sidebar + top bar stay
  /// visible) instead of as a pushed page without navigation.
  bool _showAccount = false;

  @override
  void initState() {
    super.initState();
    // Rebuild navigation when permissions or accounts change (admin
    // edits them from the Users & Permissions screen).
    PermissionStore.instance.addListener(_rebuild);
    MockAuthService.instance.addListener(_rebuild);
    _authController.addListener(_rebuild);
  }

  void _rebuild() {
    if (!mounted) return;
    setState(() {
      if (_authController.currentUser == null) _showAccount = false;
      final visible = _visibleNavigationIndices;
      if (visible.isNotEmpty && !visible.contains(_selectedIndex)) {
        _selectedIndex = visible.first;
      }
    });
  }

  @override
  void dispose() {
    PermissionStore.instance.removeListener(_rebuild);
    MockAuthService.instance.removeListener(_rebuild);
    _authController.removeListener(_rebuild);
    super.dispose();
  }

  static const List<_NavigationItem> _navigationItems = [
    _NavigationItem(
      title: 'Dashboard',
      icon: Icons.dashboard_outlined,
      section: 'OVERVIEW',
      permission: Permission.viewDashboard,
    ),
    _NavigationItem(
      title: 'Patients',
      icon: Icons.people_outline,
      section: 'MANAGEMENT',
      permission: Permission.viewPatients,
    ),
    _NavigationItem(
      title: 'Medications',
      icon: Icons.medication_outlined,
      section: 'MANAGEMENT',
      permission: Permission.viewMedications,
    ),
    _NavigationItem(
      title: 'Medication Orders',
      icon: Icons.assignment_outlined,
      section: 'MANAGEMENT',
      permission: Permission.viewMedicationOrders,
    ),
    _NavigationItem(
      title: 'Medication Tracking',
      icon: Icons.fact_check_outlined,
      section: 'OPERATIONS',
      permission: Permission.verifyMedication,
    ),
    _NavigationItem(
      title: 'History',
      icon: Icons.history,
      section: 'OPERATIONS',
      permission: Permission.viewHistory,
    ),
    _NavigationItem(
      title: 'Wristbands',
      icon: Icons.watch_outlined,
      section: 'SYSTEM',
      permission: Permission.manageWristbands,
    ),
    _NavigationItem(
      title: 'Users & Permissions',
      icon: Icons.admin_panel_settings_outlined,
      section: 'SYSTEM',
      permission: Permission.manageUsers,
    ),
    _NavigationItem(
      title: 'Settings',
      icon: Icons.settings_outlined,
      section: 'SYSTEM',
      permission: Permission.manageSettings,
    ),
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  // --------------------------------------------------
  // ROLE-BASED NAVIGATION
  // --------------------------------------------------

  List<int> get _visibleNavigationIndices => [
    for (int i = 0; i < _navigationItems.length; i++)
      if (AuthGuard.can(_navigationItems[i].permission)) i,
  ];

  Widget _buildVisibleNavigationItems(bool compact) {
    final indices = _visibleNavigationIndices;
    final widgets = <Widget>[];

    for (int position = 0; position < indices.length; position++) {
      final index = indices[position];
      final item = _navigationItems[index];

      if (!compact &&
          (position == 0 ||
              item.section !=
                  _navigationItems[indices[position - 1]].section)) {
        widgets.add(_buildSectionTitle(item.section));
      }

      widgets.add(_buildNavigationButton(index: index, compact: compact));

      if (!compact) {
        widgets.add(const SizedBox(height: 5));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: widgets,
    );
  }

  // --------------------------------------------------
  // GENERAL GETTERS
  // --------------------------------------------------

  String get _currentDate {
    final now = DateTime.now();
    return '${now.day} ${_months[now.month - 1]} ${now.year}';
  }

  String get _userName {
    return _authController.currentUser?.fullName ?? 'Unknown User';
  }

  String get _userRole {
    return _authController.currentUser?.role.displayName ?? 'Unknown Role';
  }

  String get _pageTitle =>
      _showAccount ? 'My Account' : _navigationItems[_selectedIndex].title;

  String get _pageSection =>
      _showAccount ? 'ACCOUNT' : _navigationItems[_selectedIndex].section;

  // --------------------------------------------------
  // NAVIGATION
  // --------------------------------------------------

  void _selectPage(int index) {
    if (!_visibleNavigationIndices.contains(index)) return;

    setState(() {
      _selectedIndex = index;
      _showAccount = false;
    });

    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  void _openAccount() {
    setState(() => _showAccount = true);

    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  // --------------------------------------------------
  // SIGN OUT
  // --------------------------------------------------

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text(
            'Are you sure you want to sign out of your account?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    _authController.signOut();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _handleProfileAction(String action) {
    switch (action) {
      case 'account':
        _openAccount();
        break;

      case 'signout':
        _signOut();
        break;
    }
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final bool isMobile = width < 760;
        final bool isCompact = width >= 760 && width < 1100;

        final double sidebarWidth = isCompact ? 78 : 250;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: theme.scaffoldBackgroundColor,
          drawer: isMobile
              ? Drawer(
                  width: 280,
                  backgroundColor: const Color(0xFF14363D),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                  child: _buildSidebar(compact: false),
                )
              : null,
          body: SizedBox.expand(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isMobile)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: SizedBox(
                        width: sidebarWidth,
                        child: _buildSidebar(compact: isCompact),
                      ),
                    ),
                  ),
                if (!isMobile) const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(isMobile: isMobile, isCompact: isCompact),
                      Expanded(child: _buildContent()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // SIDEBAR
  // --------------------------------------------------

  Widget _buildSidebar({required bool compact}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF173F46), Color(0xFF14363D), Color(0xFF102D34)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.teal.withValues(alpha: 0.055),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildBrand(compact),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 20),
                  child: const Divider(height: 35, color: Color(0xFF34565A)),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: compact ? 9 : 14),
                    children: [_buildVisibleNavigationItems(compact)],
                  ),
                ),
                _buildProfile(compact),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // BRAND
  // --------------------------------------------------

  Widget _buildBrand(bool compact) {
    if (compact) {
      return const Padding(
        padding: EdgeInsets.only(top: 22),
        child: Center(child: MediTraceIcon(width: 41)),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: Row(
        children: [
          const MediTraceIcon(width: 41),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Medi',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(
                        text: 'Trace',
                        style: TextStyle(
                          color: MediTraceColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(fontSize: 20, letterSpacing: -0.6),
                ),
                SizedBox(height: 3),
                Text(
                  'CLINICAL VERIFICATION',
                  style: TextStyle(
                    color: Color(0xFF9DB8B5),
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SECTION TITLES
  // --------------------------------------------------

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 10),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF8EAAA7),
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.3,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // NAVIGATION BUTTONS
  // --------------------------------------------------

  Widget _buildNavigationButton({required int index, required bool compact}) {
    final item = _navigationItems[index];
    final selected = !_showAccount && _selectedIndex == index;

    return Tooltip(
      message: compact ? item.title : '',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: InkWell(
          onTap: () => _selectPage(index),
          borderRadius: BorderRadius.circular(11),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: 46,
            padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.teal.withValues(alpha: 0.19)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: selected
                    ? AppColors.teal.withValues(alpha: 0.32)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              mainAxisAlignment: compact
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (!compact && selected)
                  Container(
                    width: 3,
                    height: 23,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: AppColors.teal,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                Icon(
                  item.icon,
                  size: 20,
                  color: selected
                      ? const Color(0xFF61D0BD)
                      : const Color(0xFFB1C5C2),
                ),
                if (!compact) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : const Color(0xFFB7C9C6),
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (selected)
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF61D0BD),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // USER PROFILE
  // --------------------------------------------------

  Widget _buildProfile(bool compact) {
    final avatar = Container(
      width: 39,
      height: 39,
      decoration: BoxDecoration(
        color: AppColors.teal,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(Icons.person_outline, color: Colors.white, size: 22),
    );

    final menu = PopupMenuButton<String>(
      tooltip: 'Account options',
      onSelected: _handleProfileAction,
      icon: const Icon(Icons.more_vert, color: Color(0xFFA9C1BE), size: 19),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'account',
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 19),
              SizedBox(width: 10),
              Text('My Account'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'signout',
          child: Row(
            children: [
              Icon(Icons.logout, size: 19),
              SizedBox(width: 10),
              Text('Sign Out'),
            ],
          ),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.all(compact ? 10 : 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFF34565A))),
      ),
      child: compact
          ? Center(
              child: PopupMenuButton<String>(
                tooltip: 'Account options',
                onSelected: _handleProfileAction,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'account',
                    child: Row(
                      children: [
                        Icon(Icons.person_outline, size: 19),
                        SizedBox(width: 10),
                        Text('My Account'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'signout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 19),
                        SizedBox(width: 10),
                        Text('Sign Out'),
                      ],
                    ),
                  ),
                ],
                child: avatar,
              ),
            )
          : Row(
              children: [
                InkWell(
                  onTap: _openAccount,
                  borderRadius: BorderRadius.circular(30),
                  child: avatar,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: InkWell(
                    onTap: _openAccount,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _userRole,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFA9C1BE),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                menu,
              ],
            ),
    );
  }

  // --------------------------------------------------
  // APPEARANCE
  // --------------------------------------------------

  Widget _buildAppearanceButton() {
    final themeController = ThemeController.instance;

    return AnimatedBuilder(
      animation: themeController,
      builder: (context, child) {
        final isDark = themeController.themeMode == ThemeMode.dark;
        final theme = Theme.of(context);

        return IconButton(
          tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
          onPressed: () {
            themeController.setThemeMode(
              isDark ? ThemeMode.light : ThemeMode.dark,
            );
          },
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) {
              return RotationTransition(
                turns: animation,
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              key: ValueKey(isDark),
              color: theme.colorScheme.onSurfaceVariant,
              size: 22,
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader({required bool isMobile, required bool isCompact}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final primaryText = colors.onSurface;
    final secondaryText = colors.onSurfaceVariant;

    return Material(
      color: colors.surface,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 15 : 25,
          vertical: isMobile ? 11 : 15,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: theme.dividerColor.withValues(alpha: 0.75),
              width: 1,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isMobile) ...[
                  Builder(
                    builder: (context) => IconButton(
                      onPressed: () {
                        _scaffoldKey.currentState?.openDrawer();
                      },
                      icon: const Icon(Icons.menu_rounded),
                      color: primaryText,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                ],

                // MediTrace Logo
                if (isMobile)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: MediTraceIcon(width: 34),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        MediTraceIcon(width: isCompact ? 34 : 38),
                        const SizedBox(width: 9),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Medi',
                                style: TextStyle(
                                  color: primaryText,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const TextSpan(
                                text: 'Trace',
                                style: TextStyle(
                                  color: MediTraceColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          style: TextStyle(
                            fontSize: isCompact ? 17 : 19,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Page Information
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _pageTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: primaryText,
                          fontSize: isMobile ? 18 : 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'Workspace',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 11,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(
                              Icons.chevron_right,
                              size: 13,
                              color: secondaryText,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              _pageSection,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.teal,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Search on large screens
                if (!isMobile && !isCompact)
                  SizedBox(width: 245, height: 39, child: _buildSearchField()),

                if (!isMobile && !isCompact) const SizedBox(width: 18),

                // Date
                if (!isMobile)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withValues(
                        alpha: 0.45,
                      ),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: secondaryText,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _currentDate,
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(width: 7),

                _buildAppearanceButton(),

                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none_rounded),
                  color: secondaryText,
                  tooltip: 'Notifications',
                ),

                const SizedBox(width: 3),

                // Account Avatar
                InkWell(
                  onTap: _openAccount,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.tealTint,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.teal.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      size: 20,
                      color: AppColors.navy,
                    ),
                  ),
                ),

                // User Information
                if (!isMobile && !isCompact) ...[
                  const SizedBox(width: 9),
                  InkWell(
                    onTap: _openAccount,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: primaryText,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _userRole,
                          style: TextStyle(color: secondaryText, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),

            // Search on mobile and compact screens
            if (isMobile || isCompact) ...[
              const SizedBox(height: 12),
              SizedBox(height: 39, child: _buildSearchField()),
            ],
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // SEARCH FIELD
  // --------------------------------------------------

  Widget _buildSearchField() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final primaryText = colors.onSurface;
    final secondaryText = colors.onSurfaceVariant;

    final fieldFill = isDark ? AppColors.darkSubtle : AppColors.canvas;

    final fieldBorder = theme.dividerColor;

    return TextField(
      style: TextStyle(fontSize: 12, color: primaryText),
      decoration: InputDecoration(
        hintText: 'Search patients, medications...',
        hintStyle: TextStyle(fontSize: 11, color: secondaryText),
        prefixIcon: Icon(Icons.search_rounded, size: 18, color: secondaryText),
        filled: true,
        fillColor: fieldFill,
        contentPadding: EdgeInsets.zero,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: fieldBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.teal, width: 1.4),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // CONTENT
  // --------------------------------------------------

  Widget _buildContent() {
    if (_showAccount) {
      return const AccountScreen(embedded: true);
    }

    if (!_visibleNavigationIndices.contains(_selectedIndex)) {
      return const Center(
        child: Text('You do not have permission to access this section.'),
      );
    }

    switch (_selectedIndex) {
      case 0:
        return DashboardScreen(
          onNewVerification: () => _selectPage(4),
          onAddPatient: () => _selectPage(1),
          onAddMedication: () => _selectPage(2),
          onOpenWristbands: () => _selectPage(6),
        );

      case 1:
        return const PatientsScreen();

      case 2:
        return const MedicationsScreen();

      case 3:
        return const MedicationOrdersScreen();

      case 4:
        return const MedicationTrackingScreen();

      case 5:
        return const HistoryScreen();

      case 6:
        return const WristbandsScreen();

      case 7:
        return const UsersPermissionsScreen();

      case 8:
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: SettingsScreen(),
        );

      default:
        final colors = Theme.of(context).colorScheme;

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _navigationItems[_selectedIndex].icon,
                size: 42,
                color: AppColors.teal,
              ),
              const SizedBox(height: 14),
              Text(
                _navigationItems[_selectedIndex].title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This section is under development.',
                style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
              ),
            ],
          ),
        );
    }
  }
}

// --------------------------------------------------
// NAVIGATION ITEM MODEL
// --------------------------------------------------

class _NavigationItem {
  final String title;
  final IconData icon;
  final String section;
  final Permission permission;

  const _NavigationItem({
    required this.title,
    required this.icon,
    required this.section,
    required this.permission,
  });
}
