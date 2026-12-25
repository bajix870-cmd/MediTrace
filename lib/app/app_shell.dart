import 'package:flutter/material.dart';
import 'package:medi_trace/core/auth/user_role.dart';

import '../core/widgets/medi_trace_logo.dart';
import '../core/localization/app_language.dart';
import '../core/theme/theme_controller.dart';
import '../core/auth/auth_controller.dart';
import '../core/auth/auth_guard.dart';
import '../core/theme/app_colors.dart';

import '../features/authentication/presentation/screens/account_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_detail_screen.dart';
import '../features/patients/presentation/screens/patients_screen.dart';
import '../features/medications/presentation/screens/medications_screen.dart';
import '../features/medication_orders/presentation/screens/medication_orders_screen.dart';
import '../features/authentication/data/mock_auth_service.dart';
import '../features/authentication/presentation/screens/users_permissions_screen.dart';
import '../features/medication_tracking/data/tracking_store.dart';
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

  final TextEditingController _searchController = TextEditingController();

  int _selectedIndex = 0;

  /// My Account opens inside the shell (sidebar + top bar stay
  /// visible) instead of as a pushed page without navigation.
  bool _showAccount = false;

  @override
  void initState() {
    super.initState();
    // Rebuild navigation when permissions or accounts change (admin
    // edits them from the Users & Permissions screen).
    LanguageController.instance.addListener(_rebuild);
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
    LanguageController.instance.removeListener(_rebuild);
    PermissionStore.instance.removeListener(_rebuild);
    MockAuthService.instance.removeListener(_rebuild);
    _authController.removeListener(_rebuild);
    _searchController.dispose();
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

  String get _pageTitle => _showAccount
      ? 'My Account'.tr
      : _navigationItems[_selectedIndex].title.tr;

  String get _pageSection =>
      _showAccount ? 'ACCOUNT'.tr : _navigationItems[_selectedIndex].section.tr;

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
                _buildSidebarFooter(compact),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SIDEBAR FOOTER
  // --------------------------------------------------

  Widget _buildSidebarFooter(bool compact) {
    if (compact) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Tooltip(
          message: 'Demo Environment'.tr,
          child: Icon(
            Icons.monitor_heart_outlined,
            color: Color(0xFF7FB8AD),
            size: 20,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF34565A)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(width: 8, height: 8),
                ),
                SizedBox(width: 8),
                Text(
                  'Demo Environment'.tr,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            SizedBox(height: 6),
            Text(
              'Simulated hospital data — frontend demo build.'.tr,
              style: TextStyle(
                color: Color(0xFFA9C1BE),
                fontSize: 10,
                height: 1.4,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'MediTrace v1.0'.tr,
              style: TextStyle(
                color: Color(0xFF7FB8AD),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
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
          Expanded(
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
                  'CLINICAL VERIFICATION'.tr,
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
        title.tr,
        style: TextStyle(
          color: const Color(0xFF8EAAA7),
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: LanguageController.instance.isArabic ? 0 : 1.3,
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
      message: compact ? item.title.tr : '',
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
                      item.title.tr,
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
                            'Workspace'.tr,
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

                TextButton(
                  onPressed: () => LanguageController.instance.toggle(),
                  style: TextButton.styleFrom(
                    foregroundColor: secondaryText,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    LanguageController.instance.isArabic
                        ? 'English'
                        : 'العربية',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                IconButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DashboardDetailScreen(
                        kind: DashboardDetailKind.priorityQueue,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.notifications_none_rounded),
                  color: secondaryText,
                  tooltip: 'Priority Queue'.tr,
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

  void _goToSearchPage(int index) {
    if (_visibleNavigationIndices.contains(index)) {
      _selectPage(index);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('This section is not available for your role.'.tr),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showGlobalSearch(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    _searchController.clear();
    if (query.isEmpty) return;

    final store = TrackingStore.instance;
    final results =
        <({IconData icon, String title, String subtitle, int pageIndex})>[];

    for (final patient in store.patients) {
      if (patient.fullName.toLowerCase().contains(query) ||
          patient.mrn.toLowerCase().contains(query) ||
          patient.id.toLowerCase().contains(query)) {
        results.add((
          icon: Icons.person_outline,
          title: patient.fullName,
          subtitle: '${'Patient ·'.tr} ${patient.mrn} · ${patient.wardId}',
          pageIndex: 1,
        ));
      }
    }
    for (final medication in store.medications) {
      if (medication.name.toLowerCase().contains(query) ||
          medication.strength.toLowerCase().contains(query)) {
        results.add((
          icon: Icons.medication_outlined,
          title: '${medication.name} ${medication.strength}',
          subtitle:
              '${'Medication ·'.tr} ${medication.form} · ${'available'.tr} ${medication.availableQuantity}',
          pageIndex: 2,
        ));
      }
    }
    for (final order in store.orders) {
      final patientName =
          store.patientById(order.patientId)?.fullName ?? order.patientId;
      final medName =
          store.medicationById(order.medicationId)?.name ?? order.medicationId;
      if (order.id.toLowerCase().contains(query) ||
          patientName.toLowerCase().contains(query) ||
          medName.toLowerCase().contains(query)) {
        results.add((
          icon: Icons.fact_check_outlined,
          title: order.id,
          subtitle:
              '$patientName · $medName ${order.doseAmount} · ${order.status.label}',
          pageIndex: 4,
        ));
      }
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${'Results for'.tr} "$rawQuery"'),
        content: SizedBox(
          width: 440,
          child: results.isEmpty
              ? Text('No matches in the demo tracking data.'.tr)
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final result in results.take(8))
                        ListTile(
                          leading: Icon(result.icon),
                          title: Text(result.title.tr),
                          subtitle: Text(result.subtitle.tr),
                          trailing: const Icon(Icons.arrow_forward, size: 18),
                          onTap: () {
                            Navigator.pop(dialogContext);
                            _goToSearchPage(result.pageIndex);
                          },
                        ),
                    ],
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Close'.tr),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final primaryText = colors.onSurface;
    final secondaryText = colors.onSurfaceVariant;

    final fieldFill = isDark ? AppColors.darkSubtle : AppColors.canvas;

    final fieldBorder = theme.dividerColor;

    return TextField(
      controller: _searchController,
      onSubmitted: _showGlobalSearch,
      textInputAction: TextInputAction.search,
      style: TextStyle(fontSize: 12, color: primaryText),
      decoration: InputDecoration(
        hintText: 'Search patients, medications...'.tr,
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
      return AccountScreen(embedded: true);
    }

    if (!_visibleNavigationIndices.contains(_selectedIndex)) {
      return Center(
        child: Text('You do not have permission to access this section.'.tr),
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
        return PatientsScreen();

      case 2:
        return MedicationsScreen();

      case 3:
        return MedicationOrdersScreen();

      case 4:
        return MedicationTrackingScreen();

      case 5:
        return HistoryScreen();

      case 6:
        return WristbandsScreen();

      case 7:
        return UsersPermissionsScreen();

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
                'This section is under development.'.tr,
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
