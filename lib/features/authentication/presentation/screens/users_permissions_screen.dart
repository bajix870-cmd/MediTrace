import 'package:flutter/material.dart';

import '../../../../core/auth/auth_controller.dart';
import '../../../../core/auth/auth_guard.dart';
import '../../../../core/auth/user_role.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/mock_auth_service.dart';
import '../../domain/entities/app_user.dart';

/// Administrator-only user & permission management.
///
/// - Add / edit / deactivate / delete doctor, nurse, pharmacist and
///   administrator accounts (persisted on this device).
/// - Toggle each clinical role's permission set; changes apply
///   immediately to navigation and action buttons across MediTrace.
/// - The administrator role is fixed at full system access. The three
///   clinical steps stay with their roles in medication tracking:
///   doctor prescribes → pharmacist confirms → nurse administers.
class UsersPermissionsScreen extends StatelessWidget {
  const UsersPermissionsScreen({super.key});

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _surface(BuildContext context) =>
      _isDark(context) ? AppColors.darkSurface : AppColors.surface;
  Color _border(BuildContext context) =>
      _isDark(context) ? AppColors.darkBorder : AppColors.border;
  Color _textPrimary(BuildContext context) =>
      _isDark(context) ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color _textSecondary(BuildContext context) =>
      _isDark(context) ? AppColors.darkTextSecondary : AppColors.textSecondary;

  static const _months = [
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

  String _formatDate(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  String _initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Color _roleColor(UserRole role) => switch (role) {
    UserRole.admin => AppColors.navy,
    UserRole.doctor => AppColors.teal,
    UserRole.nurse => AppColors.success,
    UserRole.pharmacist => AppColors.warning,
  };

  StatusType _roleBadgeType(UserRole role) => switch (role) {
    UserRole.admin => StatusType.neutral,
    UserRole.doctor => StatusType.info,
    UserRole.nurse => StatusType.success,
    UserRole.pharmacist => StatusType.warning,
  };

  IconData _roleIcon(UserRole role) => switch (role) {
    UserRole.admin => Icons.admin_panel_settings_outlined,
    UserRole.doctor => Icons.medical_services_outlined,
    UserRole.pharmacist => Icons.medication_outlined,
    UserRole.nurse => Icons.healing_outlined,
  };

  void _toastError(BuildContext context, Object error) {
    AppToast.show(
      context,
      message: error.toString().replaceFirst('Exception: ', ''),
      type: ToastType.error,
    );
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title.tr),
        content: Text(message.tr),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmLabel.tr),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _toggleActive(BuildContext context, AppUser user) async {
    try {
      MockAuthService.instance.setUserActive(user.id, !user.isActive);
      if (!context.mounted) return;
      AppToast.show(
        context,
        message: user.isActive
            ? '${user.fullName} ${'deactivated.'.tr}'
            : '${user.fullName} ${'activated.'.tr}',
        type: ToastType.success,
      );
    } catch (e) {
      if (context.mounted) _toastError(context, e);
    }
  }

  Future<void> _deleteUser(BuildContext context, AppUser user) async {
    final confirmed = await _confirm(
      context,
      title: 'Delete User',
      message:
          'Delete the account for ${user.fullName} (${user.email})? '
          'This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!context.mounted || !confirmed) return;
    try {
      MockAuthService.instance.deleteUser(user.id);
      if (!context.mounted) return;
      AppToast.show(
        context,
        message: '${user.fullName} ${'deleted.'.tr}',
        type: ToastType.success,
      );
    } catch (e) {
      if (context.mounted) _toastError(context, e);
    }
  }

  Future<void> _resetUsers(BuildContext context) async {
    final confirmed = await _confirm(
      context,
      title: 'Reset Demo Users',
      message:
          'Restore the four original demo accounts? Accounts you added '
          'or edited will be replaced.',
      confirmLabel: 'Reset',
    );
    if (!context.mounted || !confirmed) return;
    MockAuthService.instance.resetDemoUsers();
    AppToast.show(
      context,
      message: 'Demo accounts restored.',
      type: ToastType.success,
    );
  }

  Future<void> _resetPermissions(BuildContext context) async {
    final confirmed = await _confirm(
      context,
      title: 'Reset Permissions',
      message:
          'Restore the default permission set for doctor, nurse and '
          'pharmacist roles?',
      confirmLabel: 'Reset',
    );
    if (!context.mounted || !confirmed) return;
    PermissionStore.instance.resetAll();
    AppToast.show(
      context,
      message: 'Permissions restored to defaults.',
      type: ToastType.success,
    );
  }

  void _showUserDialog(BuildContext context, {AppUser? editing}) {
    showDialog<void>(
      context: context,
      builder: (_) => _UserFormDialog(editing: editing),
    );
  }

  Widget _sectionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.tr,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle.tr,
                      style: TextStyle(
                        fontSize: 12,
                        color: _textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _userRow(BuildContext context, AppUser user, AppUser? me) {
    final isMe = user.id == me?.id;
    final color = _isDark(context) && user.role == UserRole.admin
        ? const Color(0xFF7FB2E5)
        : _roleColor(user.role);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.16),
        foregroundColor: color,
        child: Text(
          _initials(user.fullName),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        ),
      ),
      title: Text(
        isMe ? '${user.fullName} (you)' : user.fullName,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: _textPrimary(context),
        ),
      ),
      subtitle: Text(
        '${user.email} · ${user.id} · ${'since'.tr} ${_formatDate(user.createdAt)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Wrap(
        spacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          StatusBadge(
            label: user.role.displayName,
            type: _roleBadgeType(user.role),
            showIcon: false,
          ),
          StatusBadge(
            label: user.isActive ? 'Active' : 'Inactive',
            type: user.isActive ? StatusType.success : StatusType.error,
            showIcon: false,
          ),
          IconButton(
            tooltip: 'Edit account'.tr,
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: () => _showUserDialog(context, editing: user),
          ),
          IconButton(
            tooltip: isMe
                ? 'You cannot deactivate your own account'
                : user.isActive
                ? 'Deactivate account'
                : 'Activate account',
            icon: Icon(
              user.isActive
                  ? Icons.pause_circle_outline
                  : Icons.play_circle_outline,
              size: 20,
            ),
            onPressed: isMe ? null : () => _toggleActive(context, user),
          ),
          IconButton(
            tooltip: isMe
                ? 'You cannot delete your own account'
                : 'Delete account',
            icon: const Icon(Icons.delete_outline, size: 20),
            color: AppColors.error,
            onPressed: isMe ? null : () => _deleteUser(context, user),
          ),
        ],
      ),
    );
  }

  Widget _permissionChips(BuildContext context, UserRole role) {
    final store = PermissionStore.instance;
    final granted = store.permissionsFor(role);
    final editable = role != UserRole.admin;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final permission in Permission.values)
          FilterChip(
            label: Text(permission.label),
            selected: granted.contains(permission),
            showCheckmark: true,
            onSelected: editable
                ? (value) => store.toggle(role, permission, value)
                : null,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final authStore = MockAuthService.instance;
    final me = AuthController.instance.currentUser;
    final roles = [
      UserRole.doctor,
      UserRole.nurse,
      UserRole.pharmacist,
      UserRole.admin,
    ];

    return AnimatedBuilder(
      animation: Listenable.merge([authStore, PermissionStore.instance]),
      builder: (context, _) {
        final users = authStore.users;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Users & Permissions'.tr,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary(context),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Manage accounts and what each role can do in MediTrace.'.tr,
                style: TextStyle(fontSize: 13, color: _textSecondary(context)),
              ),
              const SizedBox(height: 24),
              _sectionCard(
                context,
                title: 'System Users',
                subtitle:
                    '${users.length} ${'accounts'.tr} · '
                    '${users.where((u) => u.isActive).length} ${'active — add, edit, deactivate or delete any account'.tr}',
                trailing: FilledButton.icon(
                  onPressed: () => _showUserDialog(context),
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  label: Text('Add User'.tr),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final user in users) _userRow(context, user, me),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _resetUsers(context),
                        icon: const Icon(Icons.restart_alt, size: 16),
                        label: Text('Reset demo accounts'.tr),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _sectionCard(
                context,
                title: 'Role Permissions',
                subtitle:
                    'Toggle a permission and it applies immediately. '
                    'Clinical steps can only belong to their own role.',
                trailing: TextButton(
                  onPressed: () => _resetPermissions(context),
                  child: Text('Reset all'.tr),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final role in roles) ...[
                      Row(
                        children: [
                          Icon(
                            _roleIcon(role),
                            color: _roleColor(role),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${role.displayName} ${'Permissions'.tr}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _textPrimary(context),
                            ),
                          ),
                          const SizedBox(width: 10),
                          StatusBadge(
                            label:
                                '${authStore.countByRole(role)} account${authStore.countByRole(role) == 1 ? '' : 's'}',
                            type: _roleBadgeType(role),
                            showIcon: false,
                          ),
                          if (PermissionStore.instance.isModified(role)) ...[
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () =>
                                  PermissionStore.instance.resetRole(role),
                              child: Text('Reset defaults'.tr),
                            ),
                          ],
                        ],
                      ),
                      if (role == UserRole.admin) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Full system access — fixed. In medication tracking the clinical steps stay with their roles: doctor prescribes → pharmacist confirms → nurse administers.'
                              .tr,
                          style: TextStyle(
                            fontSize: 12,
                            color: _textSecondary(context),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      _permissionChips(context, role),
                      if (role != roles.last) const SizedBox(height: 24),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Changes are saved on this device. In the backend phase, users and permissions move server-side and every change is re-checked on the server.'
                    .tr,
                style: TextStyle(fontSize: 12, color: _textSecondary(context)),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- form

class _UserFormDialog extends StatefulWidget {
  const _UserFormDialog({this.editing});

  final AppUser? editing;

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  late UserRole _role;
  late bool _isActive;
  bool _obscurePassword = true;

  bool get _isEditing => widget.editing != null;

  bool get _isSelf =>
      widget.editing?.id == AuthController.instance.currentUser?.id;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.editing?.fullName ?? '',
    );
    _emailController = TextEditingController(text: widget.editing?.email ?? '');
    _role = widget.editing?.role ?? UserRole.doctor;
    _isActive = widget.editing?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final store = MockAuthService.instance;
    try {
      if (_isEditing) {
        store.updateUser(
          widget.editing!.id,
          fullName: _nameController.text,
          email: _emailController.text,
          role: _role,
          isActive: _isActive,
          password: _passwordController.text,
        );
        final updated = store.userById(widget.editing!.id);
        if (updated != null) {
          AuthController.instance.updateCurrentUser(updated);
        }
        if (!mounted) return;
        Navigator.pop(context);
        AppToast.show(
          context,
          message: 'Account updated.'.tr,
          type: ToastType.success,
        );
      } else {
        final created = store.createUser(
          fullName: _nameController.text,
          email: _emailController.text,
          role: _role,
          password: _passwordController.text,
        );
        if (!mounted) return;
        Navigator.pop(context);
        AppToast.show(
          context,
          message:
              '${created.fullName} ${'added as'.tr} ${created.role.displayName} (${created.id}).',
          type: ToastType.success,
        );
      }
    } catch (e) {
      AppToast.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        type: ToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Account' : 'Add User'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_isEditing)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '${widget.editing!.id} · ${'member since'.tr} '
                      '${widget.editing!.createdAt.day}/${widget.editing!.createdAt.month}/${widget.editing!.createdAt.year}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Full name'.tr,
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Please enter the full name.'.tr
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email'.tr,
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return 'Please enter the email.'.tr;
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
                      return 'Please enter a valid email address.'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  initialValue: _role,
                  decoration: InputDecoration(
                    labelText: 'Role'.tr,
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  items: [
                    for (final role in UserRole.values)
                      DropdownMenuItem(
                        value: role,
                        enabled: !_isSelf || role == _role,
                        child: Text(
                          '${role.displayName} — ${role.description}',
                        ),
                      ),
                  ],
                  onChanged: _isSelf
                      ? null
                      : (value) => setState(() => _role = value ?? _role),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: _isEditing
                        ? 'New password (leave blank to keep)'
                        : 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? 'Show password'
                          : 'Hide password',
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (value) {
                    final text = value ?? '';
                    if (text.isEmpty) {
                      return _isEditing ? null : 'Please enter a password.';
                    }
                    if (text.length < 6) {
                      return 'Password must be at least 6 characters.'.tr;
                    }
                    return null;
                  },
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Account active'.tr),
                    subtitle: Text(
                      _isSelf
                          ? 'You cannot deactivate your own account.'
                          : 'Inactive accounts cannot sign in.',
                    ),
                    value: _isActive,
                    onChanged: _isSelf
                        ? null
                        : (value) => setState(() => _isActive = value),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'.tr),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Save Changes'.tr : 'Add User'.tr),
        ),
      ],
    );
  }
}
