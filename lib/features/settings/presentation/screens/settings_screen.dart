import 'package:flutter/material.dart';

import '../../../../core/localization/app_language.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  String _dateFormat = 'DD MMM YYYY';

  bool _emailNotifications = true;
  bool _systemNotifications = true;
  bool _securityNotifications = true;

  String get _themeMode => ThemeController.instance.themeModeName;
  bool _compactMode = false;

  // Dynamic theme colors
  Color get _primaryText => Theme.of(context).colorScheme.onSurface;
  Color get _secondaryText => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _surface => Theme.of(context).colorScheme.surface;
  Color get _border => Theme.of(context).dividerColor;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _tealTint => _isDark ? AppColors.darkTealTint : AppColors.tealTint;

  Color get _fieldFill => _isDark ? AppColors.darkSubtle : AppColors.subtle;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Establish a dependency on the current theme.
    Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 24),
        _buildTabs(),
        const SizedBox(height: 20),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildGeneralTab(),
              _buildAppearanceTab(),
              _buildAccountTab(),
              _buildSystemTab(),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Settings'.tr,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: _primaryText,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Manage your application preferences and account settings.'.tr,
          style: TextStyle(fontSize: 14, color: _secondaryText),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // TABS
  // --------------------------------------------------

  Widget _buildTabs() {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isDark ? 0.08 : 0.025),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          indicator: BoxDecoration(
            color: _tealTint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.teal.withValues(alpha: 0.18)),
          ),
          labelColor: AppColors.teal,
          unselectedLabelColor: _secondaryText,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          labelPadding: const EdgeInsets.symmetric(horizontal: 14),
          indicatorPadding: const EdgeInsets.all(2),
          splashFactory: NoSplash.splashFactory,
          tabs: [
            Tab(
              height: 44,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.tune_rounded, size: 17),
                  SizedBox(width: 8),
                  Text('General'.tr),
                ],
              ),
            ),
            Tab(
              height: 44,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.palette_outlined, size: 17),
                  SizedBox(width: 8),
                  Text('Appearance'.tr),
                ],
              ),
            ),
            Tab(
              height: 44,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.person_outline_rounded, size: 17),
                  SizedBox(width: 8),
                  Text('Account'.tr),
                ],
              ),
            ),
            Tab(
              height: 44,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline_rounded, size: 17),
                  SizedBox(width: 8),
                  Text('System'.tr),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // GENERAL TAB
  // --------------------------------------------------

  Widget _buildGeneralTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            'Regional Preferences',
            'Configure language and regional formatting.',
          ),
          const SizedBox(height: 16),
          _buildSettingsCard(
            children: [
              _buildDropdownSetting(
                icon: Icons.language_rounded,
                title: 'Application Language',
                subtitle: 'Choose your preferred language.',
                value: LanguageController.instance.isArabic
                    ? 'Arabic'
                    : 'English',
                items: const ['English', 'Arabic'],
                onChanged: (value) {
                  if (value != null) {
                    LanguageController.instance.setLanguage(
                      value == 'Arabic'
                          ? AppLanguage.arabic
                          : AppLanguage.english,
                    );
                  }
                },
              ),
              _buildDivider(),
              _buildDropdownSetting(
                icon: Icons.calendar_month_outlined,
                title: 'Date Format',
                subtitle: 'Choose how dates are displayed.',
                value: _dateFormat,
                items: const ['DD MMM YYYY', 'MM/DD/YYYY', 'YYYY-MM-DD'],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _dateFormat = value);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 28),
          _buildSectionTitle(
            'Notifications',
            'Control which notifications you receive.',
          ),
          const SizedBox(height: 16),
          _buildSettingsCard(
            children: [
              _buildSwitchSetting(
                icon: Icons.email_outlined,
                title: 'Email Notifications',
                subtitle: 'Receive important updates by email.',
                value: _emailNotifications,
                onChanged: (value) {
                  setState(() => _emailNotifications = value);
                },
              ),
              _buildDivider(),
              _buildSwitchSetting(
                icon: Icons.notifications_active_outlined,
                title: 'System Notifications',
                subtitle: 'Receive system alerts and updates.',
                value: _systemNotifications,
                onChanged: (value) {
                  setState(() => _systemNotifications = value);
                },
              ),
              _buildDivider(),
              _buildSwitchSetting(
                icon: Icons.security_outlined,
                title: 'Security Notifications',
                subtitle: 'Receive alerts about security events.',
                value: _securityNotifications,
                onChanged: (value) {
                  setState(() => _securityNotifications = value);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // APPEARANCE TAB
  // --------------------------------------------------

  Widget _buildAppearanceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            'Appearance',
            'Customize the visual experience of MediTrace.',
          ),
          const SizedBox(height: 16),
          _buildSettingsCard(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.brightness_6_outlined,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Theme Mode'.tr,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _primaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select your preferred application theme.'.tr,
                      style: TextStyle(fontSize: 12, color: _secondaryText),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildThemeOption('Light', Icons.light_mode_outlined),
                        _buildThemeOption('Dark', Icons.dark_mode_outlined),
                        _buildThemeOption(
                          'System',
                          Icons.settings_suggest_outlined,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _buildDivider(),
              _buildSwitchSetting(
                icon: Icons.view_compact_outlined,
                title: 'Compact Layout',
                subtitle: 'Use a more compact interface layout.',
                value: _compactMode,
                onChanged: (value) {
                  setState(() => _compactMode = value);
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildInfoCard(
            icon: Icons.palette_outlined,
            title: 'Clinical Hybrid Design',
            description:
                'MediTrace uses a clinical interface with medical teal accents '
                'to maintain a clear and consistent healthcare experience.',
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption(String theme, IconData icon) {
    final selected = _themeMode == theme;

    return InkWell(
      onTap: () async {
        final mode = switch (theme) {
          'Dark' => ThemeMode.dark,
          'System' => ThemeMode.system,
          _ => ThemeMode.light,
        };

        await ThemeController.instance.setThemeMode(mode);

        if (mounted) {
          setState(() {});
        }
      },
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? _tealTint : _fieldFill,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(
            color: selected ? AppColors.teal : _border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppColors.teal : _secondaryText,
            ),
            const SizedBox(width: 8),
            Text(
              theme.tr,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.teal : _primaryText,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 8),
              const Icon(Icons.check_circle, size: 16, color: AppColors.teal),
            ],
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ACCOUNT TAB
  // --------------------------------------------------

  Widget _buildAccountTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            'Account Information',
            'View your profile and account details.',
          ),
          const SizedBox(height: 16),
          _buildSettingsCard(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _tealTint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.teal,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dr. Maya Chen'.tr,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _primaryText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Clinical Administrator'.tr,
                            style: TextStyle(
                              fontSize: 13,
                              color: _secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.verified_user_outlined,
                      color: AppColors.success,
                    ),
                  ],
                ),
              ),
              _buildDivider(),
              _buildAccountDetail(
                'Account Role',
                'Clinical Admin',
                Icons.admin_panel_settings_outlined,
              ),
              _buildDivider(),
              _buildAccountDetail(
                'Account Status',
                'Active',
                Icons.check_circle_outline,
              ),
              _buildDivider(),
              _buildAccountDetail(
                'Access Level',
                'Administrator',
                Icons.security_outlined,
              ),
            ],
          ),
          const SizedBox(height: 28),
          _buildSectionTitle('Security', 'Manage your account security.'),
          const SizedBox(height: 16),
          _buildSettingsCard(
            children: [
              _buildActionSetting(
                icon: Icons.lock_outline_rounded,
                title: 'Change Password',
                subtitle: 'Update your account password.',
                onTap: () => _showComingSoon('Change Password'),
              ),
              _buildDivider(),
              _buildActionSetting(
                icon: Icons.phonelink_lock_outlined,
                title: 'Two-Factor Authentication',
                subtitle: 'Manage additional account protection.',
                onTap: () => _showComingSoon('Two-Factor Authentication'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _buildSectionTitle('Session', 'Manage your current session.'),
          const SizedBox(height: 16),
          _buildSettingsCard(
            children: [
              _buildActionSetting(
                icon: Icons.logout_rounded,
                title: 'Sign Out',
                subtitle: 'Sign out from your MediTrace account.',
                isDestructive: true,
                onTap: _showSignOutDialog,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SYSTEM TAB
  // --------------------------------------------------

  Widget _buildSystemTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            'System Information',
            'Application and environment information.',
          ),
          const SizedBox(height: 16),
          _buildSettingsCard(
            children: [
              _buildAccountDetail(
                'Application',
                'MediTrace',
                Icons.local_hospital_outlined,
              ),
              _buildDivider(),
              _buildAccountDetail(
                'Application Version',
                '1.0.0',
                Icons.tag_rounded,
              ),
              _buildDivider(),
              _buildAccountDetail('Platform', 'Flutter', Icons.code_rounded),
              _buildDivider(),
              _buildAccountDetail(
                'Database',
                'Demo Environment',
                Icons.storage_outlined,
              ),
              _buildDivider(),
              _buildAccountDetail(
                'Hardware Integration',
                'Not Connected',
                Icons.sensors_outlined,
              ),
            ],
          ),
          const SizedBox(height: 28),
          _buildInfoCard(
            icon: Icons.info_outline_rounded,
            title: 'About MediTrace',
            description:
                'MediTrace is a clinical medication verification system '
                'designed to support patient identity verification, '
                'medication identification, and medication order matching.',
          ),
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                Text(
                  'MediTrace'.tr,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Clinical Verification System · Version 1.0.0'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: _secondaryText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SHARED COMPONENTS
  // --------------------------------------------------

  Widget _buildSectionTitle(String title, String subtitle) {
    title = title.tr;
    subtitle = subtitle.tr;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _primaryText,
          ),
        ),
        const SizedBox(height: 5),
        Text(subtitle, style: TextStyle(fontSize: 13, color: _secondaryText)),
      ],
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: _border,
      indent: 20,
      endIndent: 20,
    );
  }

  Widget _buildDropdownSetting({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    title = title.tr;
    subtitle = subtitle.tr;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _buildIconContainer(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: _secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 155,
            child: DropdownButtonFormField<String>(
              initialValue: value,
              isExpanded: true,
              dropdownColor: _surface,
              iconEnabledColor: _secondaryText,
              style: TextStyle(fontSize: 12, color: _primaryText),
              decoration: InputDecoration(
                filled: true,
                fillColor: _fieldFill,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: const BorderSide(
                    color: AppColors.teal,
                    width: 1.5,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: BorderSide(color: _border),
                ),
              ),
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item.tr,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: _primaryText),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchSetting({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    title = title.tr;
    subtitle = subtitle.tr;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          _buildIconContainer(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: _secondaryText),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: AppColors.teal,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildAccountDetail(String title, String value, IconData icon) {
    title = title.tr;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _buildIconContainer(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 13, color: _secondaryText),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSetting({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? AppColors.error : _primaryText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            _buildIconContainer(
              icon,
              color: isDestructive ? AppColors.error : AppColors.teal,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.tr,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle.tr,
                    style: TextStyle(fontSize: 12, color: _secondaryText),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDestructive ? AppColors.error : _secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconContainer(IconData icon, {Color? color}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: _tealTint,
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Icon(icon, size: 19, color: color ?? AppColors.teal),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _tealTint,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.palette_outlined, color: AppColors.teal, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.tr,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description.tr,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: _secondaryText,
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
  // DIALOGS
  // --------------------------------------------------

  void _showComingSoon(String feature) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.large),
          ),
          title: Text(feature.tr),
          content: Text(
            'This feature will be available in a future release.'.tr,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Close'.tr),
            ),
          ],
        );
      },
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.large),
          ),
          icon: const Icon(
            Icons.logout_rounded,
            color: AppColors.error,
            size: 30,
          ),
          title: Text('Sign Out'.tr),
          content: Text('Are you sure you want to sign out of MediTrace?'.tr),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel'.tr),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () {
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Sign out action is not connected yet.'.tr),
                  ),
                );
              },
              child: Text('Sign Out'.tr),
            ),
          ],
        );
      },
    );
  }
}
