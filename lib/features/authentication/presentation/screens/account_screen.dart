import 'package:flutter/material.dart';

import '../../../../core/auth/auth_controller.dart';
import '../../../../core/auth/auth_guard.dart';
import '../../../../core/auth/user_role.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../dashboard/presentation/screens/dashboard_detail_screen.dart';
import '../../../medication_tracking/data/tracking_store.dart';
import '../../data/mock_auth_service.dart';
import '../../domain/entities/app_user.dart';
import 'login_screen.dart';
import 'users_permissions_screen.dart';

const _months = [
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

/// My Account — one template for every role. The layout is shared,
/// while the professional details, activity shortcuts, permissions
/// and notification options change with the signed-in user's role
/// (administrator / doctor / nurse / pharmacist).
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, this.embedded = false});

  /// When true the screen renders inside the app shell — the
  /// sidebar and top bar stay visible — instead of as a pushed
  /// page with its own app bar.
  final bool embedded;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  /// Demo notification preferences, keyed by option id. Stored on
  /// this device only until the backend owns user preferences.
  final Map<String, bool> _notificationPrefs = {};

  // ---------------------------------------------------------- helpers

  String _formatDate(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  String _formatDateTime(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final suffix = d.hour < 12 ? 'AM' : 'PM';
    return '${_formatDate(d)} · $hour:$minute $suffix';
  }

  String _initials(String fullName) {
    final words = fullName
        .replaceAll('.', ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    const titles = {'dr', 'doctor', 'nurse', 'pharmacist'};
    if (words.length > 1 && titles.contains(words.first.toLowerCase())) {
      words.removeAt(0);
    }
    if (words.length == 1) return words.first[0].toUpperCase();
    return '${words.first[0]}${words.last[0]}'.toUpperCase();
  }

  Color _roleColor(UserRole role) => switch (role) {
    UserRole.doctor => AppColors.teal,
    UserRole.admin => AppColors.navy,
    UserRole.nurse => AppColors.success,
    UserRole.pharmacist => AppColors.warning,
  };

  IconData _roleIcon(UserRole role) => switch (role) {
    UserRole.doctor => Icons.medical_services_outlined,
    UserRole.admin => Icons.admin_panel_settings_outlined,
    UserRole.nurse => Icons.health_and_safety_outlined,
    UserRole.pharmacist => Icons.medication_outlined,
  };

  String _deviceLabel(UserRole role) => switch (role) {
    UserRole.doctor => 'Doctor workstation',
    UserRole.admin => 'Administrator console',
    UserRole.nurse => 'iPad — Nurse station',
    UserRole.pharmacist => 'Pharmacy terminal',
  };

  void _openDetail(DashboardDetailKind kind) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DashboardDetailScreen(kind: kind)),
    );
  }

  void _openUsersAndPermissions() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const UsersPermissionsScreen()));
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out of MediTrace?'),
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
      ),
    );

    if (confirmed != true || !mounted) return;

    AuthController.instance.signOut();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ---------------------------------------------------------- dialogs

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
    );
  }

  Future<void> _showEditProfileDialog(AppUser user) async {
    final nameController = TextEditingController(text: user.fullName);
    final emailController = TextEditingController(text: user.email);
    String? errorText;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: const Text('Edit Profile'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: _fieldDecoration(
                      'Full name',
                      Icons.person_outline,
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: emailController,
                    decoration: _fieldDecoration(
                      'Email address',
                      Icons.email_outlined,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      errorText!,
                      style: TextStyle(
                        color: Theme.of(dialogContext).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'Role and account status are managed by the administrator.',
                    style: TextStyle(
                      color: Theme.of(dialogContext)
                          .colorScheme
                          .onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  final email = emailController.text.trim();
                  if (name.isEmpty) {
                    setDialogState(() => errorText = 'Full name is required.');
                    return;
                  }
                  if (!email.contains('@') || !email.contains('.')) {
                    setDialogState(
                      () => errorText = 'Enter a valid email address.',
                    );
                    return;
                  }
                  try {
                    MockAuthService.instance.updateUser(
                      user.id,
                      fullName: name,
                      email: email,
                      role: user.role,
                      isActive: user.isActive,
                    );
                    final updated = MockAuthService.instance.userById(user.id);
                    if (updated != null) {
                      AuthController.instance.updateCurrentUser(updated);
                    }
                    Navigator.pop(dialogContext, true);
                  } catch (e) {
                    setDialogState(
                      () => errorText = e.toString().replaceFirst(
                        'Exception: ',
                        '',
                      ),
                    );
                  }
                },
                child: const Text('Save Changes'),
              ),
            ],
          );
        },
      ),
    );

    nameController.dispose();
    emailController.dispose();
    if (saved == true) _showMessage('Profile updated.');
  }

  Future<void> _showChangePasswordDialog(AppUser user) async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    String? errorText;

    final changed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: const Text('Change Password'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: currentController,
                    obscureText: true,
                    decoration: _fieldDecoration(
                      'Current password',
                      Icons.lock_outline,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: newController,
                    obscureText: true,
                    decoration: _fieldDecoration(
                      'New password',
                      Icons.lock_reset_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: confirmController,
                    obscureText: true,
                    decoration: _fieldDecoration(
                      'Confirm new password',
                      Icons.verified_outlined,
                    ),
                    onSubmitted: (_) => Navigator.pop(dialogContext, false),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      errorText!,
                      style: TextStyle(
                        color: Theme.of(dialogContext).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final current = currentController.text;
                  final next = newController.text;
                  final confirm = confirmController.text;
                  if (next.length < 8) {
                    setDialogState(
                      () => errorText =
                          'New password must be at least 8 characters.',
                    );
                    return;
                  }
                  if (next != confirm) {
                    setDialogState(
                      () => errorText = 'The two passwords do not match.',
                    );
                    return;
                  }
                  final ok = MockAuthService.instance.changePassword(
                    userId: user.id,
                    currentPassword: current,
                    newPassword: next,
                  );
                  if (!ok) {
                    setDialogState(
                      () => errorText = 'Current password is incorrect.',
                    );
                    return;
                  }
                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Update Password'),
              ),
            ],
          );
        },
      ),
    );

    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    if (changed == true) _showMessage('Password updated.');
  }

  // ---------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        AuthController.instance,
        ThemeController.instance,
        PermissionStore.instance,
        MockAuthService.instance,
        TrackingStore.instance,
      ]),
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final user = AuthController.instance.currentUser;
    final theme = Theme.of(context);

    if (user == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: 12),
              const Text('No authenticated account found.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                child: const Text('Go to Sign In'),
              ),
            ],
          ),
        ),
      );
    }

    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.contentPadding),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final profile = _buildProfileCard(context, user);
          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildActivitySection(context, user),
              const SizedBox(height: AppSpacing.xxl),
              _buildProfessionalCard(context, user),
              const SizedBox(height: AppSpacing.xxl),
              _buildAccountInfoCard(context, user),
              const SizedBox(height: AppSpacing.xxl),
              _buildPermissionsCard(context, user),
              const SizedBox(height: AppSpacing.xxl),
              _buildSwitchModeCard(context, user),
              const SizedBox(height: AppSpacing.xxl),
              _buildSecurityCard(context, user),
            ],
          );

          if (constraints.maxWidth < 960) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                profile,
                const SizedBox(height: AppSpacing.xxl),
                details,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 340, child: profile),
              const SizedBox(width: AppSpacing.xxl),
              Expanded(child: details),
            ],
          );
        },
      ),
    );

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Account'),
        backgroundColor: theme.colorScheme.surface,
      ),
      body: body,
    );
  }

  // ---------------------------------------------------------- profile

  Widget _buildProfileCard(BuildContext context, AppUser user) {
    final roleColor = _roleColor(user.role);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.navyLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.tealTint,
            child: Text(
              _initials(user.fullName),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            user.role.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: roleColor.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_roleIcon(user.role), size: 14, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      user.role.displayName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      user.isActive ? Icons.check_circle : Icons.cancel,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      user.isActive ? 'Active' : 'Inactive',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: Colors.white.withValues(alpha: 0.18), height: 1),
          const SizedBox(height: 16),
          _profileFact('User ID', user.id),
          const SizedBox(height: 10),
          _profileFact('Member since', _formatDate(user.createdAt)),
          const SizedBox(height: 10),
          _profileFact('Signed in on', _deviceLabel(user.role)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _showEditProfileDialog(user),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit Profile'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.tealTint,
                foregroundColor: AppColors.navy,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileFact(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------- activity

  List<_ActivityStat> _activityStats(AppUser user) {
    final store = TrackingStore.instance;

    switch (user.role) {
      case UserRole.doctor:
        final mine = store.orders.where((o) => o.prescribedById == user.id);
        return [
          _ActivityStat(
            icon: Icons.description_outlined,
            label: 'My prescriptions',
            subtitle: 'Treatments you created',
            value: mine.length,
            color: AppColors.teal,
            onTap: () => _openDetail(DashboardDetailKind.doctorOrders),
          ),
          _ActivityStat(
            icon: Icons.local_pharmacy_outlined,
            label: 'Waiting at pharmacy',
            subtitle: 'Not confirmed yet',
            value: mine
                .where((o) => o.status == TreatmentStatus.atPharmacy)
                .length,
            color: AppColors.warning,
            onTap: () => _openDetail(DashboardDetailKind.pharmacistPending),
          ),
          _ActivityStat(
            icon: Icons.fact_check_outlined,
            label: 'With nurse',
            subtitle: 'Confirmed treatments',
            value: mine
                .where((o) => o.status == TreatmentStatus.withNurse)
                .length,
            color: AppColors.success,
            onTap: () => _openDetail(DashboardDetailKind.doctorOrders),
          ),
        ];
      case UserRole.pharmacist:
        return [
          _ActivityStat(
            icon: Icons.pending_outlined,
            label: 'Waiting for confirmation',
            subtitle: 'Pharmacy queue',
            value: store.pharmacyQueue.length,
            color: AppColors.warning,
            onTap: () => _openDetail(DashboardDetailKind.pharmacistPending),
          ),
          _ActivityStat(
            icon: Icons.verified_outlined,
            label: 'Confirmed by me',
            subtitle: 'Sent to the nurse',
            value: store.orders
                .where((o) => o.pharmacyConfirmedById == user.id)
                .length,
            color: AppColors.success,
            onTap: () => _openDetail(DashboardDetailKind.pharmacistPending),
          ),
          _ActivityStat(
            icon: Icons.medication_outlined,
            label: 'With nurse now',
            subtitle: 'Ready for administration',
            value: store.nurseQueue.length,
            color: AppColors.teal,
            onTap: () => _openDetail(DashboardDetailKind.nurseDue),
          ),
        ];
      case UserRole.nurse:
        final mine = store.steps.where((s) => s.actorId == user.id);
        return [
          _ActivityStat(
            icon: Icons.alarm_outlined,
            label: 'Due with nurse',
            subtitle: 'Treatments to give',
            value: store.nurseQueue.length,
            color: AppColors.teal,
            onTap: () => _openDetail(DashboardDetailKind.nurseDue),
          ),
          _ActivityStat(
            icon: Icons.check_circle_outline,
            label: 'Administered by me',
            subtitle: 'Doses you confirmed',
            value: mine
                .where((s) => s.action == TreatmentAction.doseAdministered)
                .length,
            color: AppColors.success,
            onTap: () => _openDetail(DashboardDetailKind.nurseDue),
          ),
          _ActivityStat(
            icon: Icons.warning_amber_outlined,
            label: 'Needs follow-up',
            subtitle: 'Refused or missed doses',
            value: store.orders.where((o) => o.needsFollowUp).length,
            color: AppColors.error,
            onTap: () => _openDetail(DashboardDetailKind.nurseDue),
          ),
        ];
      case UserRole.admin:
        final users = MockAuthService.instance.users;
        return [
          _ActivityStat(
            icon: Icons.people_outline,
            label: 'Active users',
            subtitle: 'Accounts on this hospital',
            value: users.where((u) => u.isActive).length,
            color: AppColors.teal,
            onTap: _openUsersAndPermissions,
          ),
          _ActivityStat(
            icon: Icons.admin_panel_settings_outlined,
            label: 'Administrators',
            subtitle: 'Full-access accounts',
            value: MockAuthService.instance.countByRole(UserRole.admin),
            color: AppColors.navy,
            onTap: _openUsersAndPermissions,
          ),
          _ActivityStat(
            icon: Icons.monitor_heart_outlined,
            label: 'Open treatments',
            subtitle: 'In progress right now',
            value: store.orders
                .where(
                  (o) =>
                      o.status != TreatmentStatus.completed &&
                      o.status != TreatmentStatus.cancelled,
                )
                .length,
            color: AppColors.success,
            onTap: () => _openDetail(DashboardDetailKind.systemActivity),
          ),
        ];
    }
  }

  String _activityTitle(AppUser user) => switch (user.role) {
    UserRole.doctor => 'My prescribing activity',
    UserRole.pharmacist => 'My pharmacy activity',
    UserRole.nurse => 'My nursing activity',
    UserRole.admin => 'System overview',
  };

  Widget _buildActivitySection(BuildContext context, AppUser user) {
    final stats = _activityStats(user);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _activityTitle(user),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final itemWidth = width < 560 ? width : (width - 24) / 3;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: stats
                  .map(
                    (stat) => SizedBox(
                      width: itemWidth,
                      child: _buildActivityCard(context, stat),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActivityCard(BuildContext context, _ActivityStat stat) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: InkWell(
        onTap: stat.onTap,
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.large),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: stat.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(stat.icon, size: 19, color: stat.color),
              ),
              const SizedBox(height: 12),
              Text(
                '${stat.value}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                stat.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                stat.subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------- cards

  Widget _buildCard(
    BuildContext context, {
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRows(BuildContext context, List<_InfoField> fields) {
    return Column(
      children: [
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) const Divider(height: 24),
          _buildInfoRow(context, fields[i]),
        ],
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, _InfoField field) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(field.icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                field.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                field.value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<_InfoField> _professionalFields(AppUser user) {
    final license = 'IQ · ${user.id}';
    final store = TrackingStore.instance;

    return switch (user.role) {
      UserRole.doctor => [
        _InfoField(
          Icons.medical_services_outlined,
          'Specialty',
          'Internal Medicine',
        ),
        _InfoField(
          Icons.local_hospital_outlined,
          'Department',
          'Internal Medicine',
        ),
        _InfoField(Icons.badge_outlined, 'Medical license', license),
        _InfoField(Icons.people_outline, 'Ward rounds', 'Ward B'),
      ],
      UserRole.nurse => [
        _InfoField(Icons.local_hospital_outlined, 'Ward', 'Ward B — Medical'),
        _InfoField(
          Icons.schedule_outlined,
          'Shift',
          'Night · 7:00 PM – 7:00 AM',
        ),
        _InfoField(Icons.badge_outlined, 'Nursing license', license),
        _InfoField(Icons.devices_outlined, 'Station', 'Nurse station — iPad'),
      ],
      UserRole.pharmacist => [
        _InfoField(
          Icons.local_pharmacy_outlined,
          'Pharmacy',
          'Central Pharmacy',
        ),
        _InfoField(
          Icons.point_of_sale_outlined,
          'Dispensing station',
          'Pharmacy window 2',
        ),
        _InfoField(Icons.badge_outlined, 'Pharmacist license', license),
        _InfoField(
          Icons.pending_outlined,
          'Current queue',
          '${store.pharmacyQueue.length} orders waiting',
        ),
      ],
      UserRole.admin => [
        _InfoField(Icons.domain_outlined, 'System scope', 'Whole hospital'),
        _InfoField(
          Icons.admin_panel_settings_outlined,
          'Admin level',
          'System Administrator',
        ),
        _InfoField(
          Icons.people_outline,
          'User accounts',
          '${MockAuthService.instance.users.where((u) => u.isActive).length} active',
        ),
        _InfoField(
          Icons.verified_user_outlined,
          'Access',
          'Full access · all ${Permission.values.length} permissions',
        ),
      ],
    };
  }

  Widget _buildProfessionalCard(BuildContext context, AppUser user) {
    return _buildCard(
      context,
      title: 'Professional Information',
      subtitle: user.role.isAdmin
          ? 'Your administrator scope in MediTrace.'
          : 'Your clinical profile in MediTrace.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRows(context, _professionalFields(user)),
          const SizedBox(height: 16),
          Text(
            'Demo professional details until the backend profile '
            'is connected.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountInfoCard(BuildContext context, AppUser user) {
    return _buildCard(
      context,
      title: 'Account Information',
      child: _buildInfoRows(context, [
        _InfoField(Icons.person_outline, 'Full Name', user.fullName),
        _InfoField(Icons.email_outlined, 'Email Address', user.email),
        _InfoField(Icons.badge_outlined, 'User ID', user.id),
        _InfoField(_roleIcon(user.role), 'Account Role', user.role.displayName),
        _InfoField(
          Icons.calendar_today_outlined,
          'Created At',
          _formatDate(user.createdAt),
        ),
        _InfoField(
          Icons.verified_outlined,
          'Account Status',
          user.isActive ? 'Active' : 'Inactive',
        ),
      ]),
    );
  }

  Widget _buildPermissionsCard(BuildContext context, AppUser user) {
    final theme = Theme.of(context);
    final granted = PermissionStore.instance.permissionsFor(user.role);
    final ordered = Permission.values.where(granted.contains).toList();

    return _buildCard(
      context,
      title: 'My Permissions',
      subtitle: user.role.isAdmin
          ? 'Administrators keep full system access.'
          : 'Permissions granted to the ${user.role.displayName} role. '
                'Managed by the administrator.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user.role.isAdmin) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.teal,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Full system access — every MediTrace feature '
                      'is available to administrators.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.teal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ordered
                .map(
                  (permission) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check,
                          size: 13,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          permission.label,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          if (user.role.isAdmin) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _openUsersAndPermissions,
              icon: const Icon(Icons.people_outline, size: 18),
              label: const Text('Manage Users & Permissions'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.teal,
                side: const BorderSide(color: AppColors.teal),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------- switch mode

  void _switchToUser(AppUser target) {
    if (target.id == AuthController.instance.currentUser?.id) return;
    AuthController.instance.switchUser(target);
    _showMessage(
      'Switched to ${target.fullName} (${target.role.displayName}).',
    );
  }

  Widget _buildSwitchModeCard(BuildContext context, AppUser user) {
    final theme = Theme.of(context);
    final users =
        MockAuthService.instance.users.where((u) => u.isActive).toList()
          ..sort((a, b) {
            final byRole = a.role.index.compareTo(b.role.index);
            return byRole != 0 ? byRole : a.fullName.compareTo(b.fullName);
          });

    return _buildCard(
      context,
      title: 'Switch Mode',
      subtitle:
          'Change the app theme, or (demo) switch to another '
          'account to preview its role pages instantly.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.brightness_6_outlined,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme mode',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Current: ${ThemeController.instance.themeModeName}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined, size: 18),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined, size: 18),
                  label: Text('Dark'),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined, size: 18),
                  label: Text('System'),
                ),
              ],
              selected: {ThemeController.instance.themeMode},
              onSelectionChanged: (selection) {
                ThemeController.instance.setThemeMode(selection.first);
              },
            ),
          ),
          const Divider(height: 28),
          Text(
            'Switch account (demo)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Active accounts on this device. Tap a user to continue '
            'as them — no sign-out needed.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: users.map((candidate) {
              final isCurrent = candidate.id == user.id;
              final color = _roleColor(candidate.role);

              return InkWell(
                onTap: isCurrent ? null : () => _switchToUser(candidate),
                mouseCursor: isCurrent
                    ? SystemMouseCursors.basic
                    : SystemMouseCursors.click,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? color.withValues(alpha: 0.12)
                        : theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isCurrent ? color : theme.dividerColor,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: color.withValues(alpha: 0.18),
                        child: Text(
                          _initials(candidate.fullName),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        candidate.fullName,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        candidate.role.displayName,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.check_circle, size: 15, color: color),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------- security

  List<_NotificationOption> _notificationOptions(UserRole role) {
    return switch (role) {
      UserRole.doctor => const [
        _NotificationOption(
          id: 'doctor_pharmacy_confirmed',
          icon: Icons.local_pharmacy_outlined,
          title: 'Pharmacy confirmed a prescription',
          subtitle: 'When the pharmacist confirms your treatment',
        ),
        _NotificationOption(
          id: 'doctor_dose_overdue',
          icon: Icons.alarm_outlined,
          title: 'Dose overdue',
          subtitle: 'When a dose passes its scheduled time',
        ),
        _NotificationOption(
          id: 'doctor_follow_up',
          icon: Icons.warning_amber_outlined,
          title: 'Follow-up needed',
          subtitle: 'When a patient refuses or misses a dose',
        ),
      ],
      UserRole.pharmacist => const [
        _NotificationOption(
          id: 'pharmacist_new_prescription',
          icon: Icons.inbox_outlined,
          title: 'New prescription waiting',
          subtitle: 'When a doctor sends a treatment to the pharmacy',
        ),
        _NotificationOption(
          id: 'pharmacist_urgent',
          icon: Icons.priority_high_outlined,
          title: 'Urgent and STAT orders',
          subtitle: 'Priority orders that need fast confirmation',
        ),
        _NotificationOption(
          id: 'pharmacist_low_stock',
          icon: Icons.inventory_2_outlined,
          title: 'Low stock warnings',
          subtitle: 'When available medication runs low',
        ),
      ],
      UserRole.nurse => const [
        _NotificationOption(
          id: 'nurse_dose_due',
          icon: Icons.alarm_outlined,
          title: 'Dose due soon',
          subtitle: 'Reminder before the next scheduled dose',
        ),
        _NotificationOption(
          id: 'nurse_dose_overdue',
          icon: Icons.timer_off_outlined,
          title: 'Overdue dose',
          subtitle: 'When a dose is more than 30 minutes late',
        ),
        _NotificationOption(
          id: 'nurse_follow_up',
          icon: Icons.warning_amber_outlined,
          title: 'Follow-up alerts',
          subtitle: 'Refused or missed doses needing review',
        ),
      ],
      UserRole.admin => const [
        _NotificationOption(
          id: 'admin_new_users',
          icon: Icons.person_add_outlined,
          title: 'New user accounts',
          subtitle: 'When an administrator creates an account',
        ),
        _NotificationOption(
          id: 'admin_permission_changes',
          icon: Icons.lock_outline,
          title: 'Permission changes',
          subtitle: 'When role permissions are edited',
        ),
        _NotificationOption(
          id: 'admin_system_summary',
          icon: Icons.monitor_heart_outlined,
          title: 'System activity summary',
          subtitle: 'Daily summary of hospital activity',
          defaultValue: false,
        ),
      ],
    };
  }

  Widget _buildSecurityCard(BuildContext context, AppUser user) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final lastSignIn = MockAuthService.instance.lastSignInAtFor(user.id);
    final options = _notificationOptions(user.role);

    return _buildCard(
      context,
      title: 'Security & Preferences',
      subtitle: 'Password, session and alerts for this account.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline, size: 20, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Password',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Your current password is required to change it.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _showChangePasswordDialog(user),
                child: const Text('Change'),
              ),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              Icon(Icons.devices_outlined, size: 20, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _deviceLabel(user.role),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lastSignIn == null
                          ? 'Current session on this device'
                          : 'Last sign-in · ${_formatDateTime(lastSignIn)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'This device',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.teal,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          Text(
            'Notifications',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          for (final option in options) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(option.icon, color: colors.primary),
              title: Text(option.title),
              subtitle: Text(option.subtitle),
              value: _notificationPrefs[option.id] ?? option.defaultValue,
              onChanged: (value) {
                setState(() => _notificationPrefs[option.id] = value);
              },
            ),
          ],
          const Divider(height: 28),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _signOut,
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Sign Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(color: colors.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Notification toggles are demo preferences stored on '
            'this device until the backend is connected.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Small value types for the role-based sections above.
// ---------------------------------------------------------------------

class _InfoField {
  const _InfoField(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
}

class _ActivityStat {
  const _ActivityStat({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final int value;
  final Color color;
  final VoidCallback onTap;
}

class _NotificationOption {
  const _NotificationOption({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.defaultValue = true,
  });

  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool defaultValue;
}
