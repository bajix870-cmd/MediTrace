import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/user_role.dart';
import '../domain/entities/app_user.dart';

/// Demo user store used by the frontend phase of MediTrace.
///
/// Accounts are managed by the administrator from the Users &
/// Permissions screen (add / edit / deactivate / delete) and persist
/// on this device. Passwords are kept in-memory as demo plaintext —
/// this is NOT real security; the backend replaces this class.
class MockAuthService extends ChangeNotifier {
  MockAuthService._();

  static final MockAuthService instance = MockAuthService._();

  static const _storageKey = 'medi_trace_users_v1';

  List<_MockAccount> _accounts = _seedAccounts();

  /// Last successful sign-in per user on this device (session memory;
  /// the backend will own this timestamp in a later phase).
  final Map<String, DateTime> _lastSignInAt = {};

  DateTime? lastSignInAtFor(String userId) => _lastSignInAt[userId];

  // ------------------------------------------------------------ queries

  List<AppUser> get users => List.unmodifiable(_accounts.map((a) => a.user));

  List<AppUser> usersByRole(UserRole role) =>
      users.where((u) => u.role == role).toList();

  int countByRole(UserRole role) => usersByRole(role).length;

  int get activeAdminCount =>
      users.where((u) => u.role == UserRole.admin && u.isActive).length;

  AppUser? userById(String id) {
    for (final account in _accounts) {
      if (account.user.id == id) return account.user;
    }
    return null;
  }

  bool emailTaken(String email, {String? exceptUserId}) {
    final normalized = email.trim().toLowerCase();
    return _accounts.any(
      (a) =>
          a.user.id != exceptUserId &&
          a.user.email.trim().toLowerCase() == normalized,
    );
  }

  // ------------------------------------------------------------ admin CRUD

  void _assertEmailAvailable(String email, {String? exceptUserId}) {
    if (emailTaken(email, exceptUserId: exceptUserId)) {
      throw Exception('An account with this email already exists.');
    }
  }

  static String _prefixFor(UserRole role) => switch (role) {
    UserRole.doctor => 'DOC',
    UserRole.nurse => 'NUR',
    UserRole.pharmacist => 'PHA',
    UserRole.admin => 'ADM',
  };

  String _nextId(UserRole role) {
    final prefix = _prefixFor(role);
    var max = 0;
    for (final account in _accounts) {
      final id = account.user.id;
      if (!id.startsWith('$prefix-')) continue;
      final n = int.tryParse(id.split('-').last) ?? 0;
      if (n > max) max = n;
    }
    return '$prefix-${(max + 1).toString().padLeft(3, '0')}';
  }

  AppUser createUser({
    required String fullName,
    required String email,
    required UserRole role,
    required String password,
  }) {
    _assertEmailAvailable(email);
    final id = _nextId(role);
    final user = AppUser(
      id: id,
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      role: role,
      isActive: true,
      createdAt: DateTime.now(),
    );
    _accounts.add(_MockAccount(user: user, password: password));
    notifyListeners();
    unawaited(_save());
    return user;
  }

  void updateUser(
    String id, {
    required String fullName,
    required String email,
    required UserRole role,
    required bool isActive,
    String? password,
  }) {
    final index = _accounts.indexWhere((a) => a.user.id == id);
    if (index < 0) throw Exception('User not found.');
    _assertEmailAvailable(email, exceptUserId: id);

    final current = _accounts[index].user;
    if (!isActive &&
        current.role == UserRole.admin &&
        current.isActive &&
        activeAdminCount <= 1) {
      throw Exception('Cannot deactivate the last active administrator.');
    }

    _accounts[index] = _MockAccount(
      user: current.copyWith(
        fullName: fullName.trim(),
        email: email.trim().toLowerCase(),
        role: role,
        isActive: isActive,
      ),
      password: (password ?? '').isEmpty
          ? _accounts[index].password
          : password!,
    );
    notifyListeners();
    unawaited(_save());
  }

  void setUserActive(String id, bool active) {
    final index = _accounts.indexWhere((a) => a.user.id == id);
    if (index < 0) throw Exception('User not found.');
    final current = _accounts[index].user;
    if (!active &&
        current.role == UserRole.admin &&
        current.isActive &&
        activeAdminCount <= 1) {
      throw Exception('Cannot deactivate the last active administrator.');
    }
    _accounts[index] = _MockAccount(
      user: current.copyWith(isActive: active),
      password: _accounts[index].password,
    );
    notifyListeners();
    unawaited(_save());
  }

  void deleteUser(String id) {
    final index = _accounts.indexWhere((a) => a.user.id == id);
    if (index < 0) throw Exception('User not found.');
    final target = _accounts[index].user;
    if (target.role == UserRole.admin &&
        target.isActive &&
        activeAdminCount <= 1) {
      throw Exception('Cannot delete the last active administrator.');
    }
    _accounts.removeAt(index);
    notifyListeners();
    unawaited(_save());
  }

  /// Self-service password change from My Account: the current
  /// password is verified before the new one replaces it.
  bool changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) {
    final index = _accounts.indexWhere((a) => a.user.id == userId);
    if (index < 0) return false;
    if (_accounts[index].password != currentPassword) return false;
    _accounts[index] = _MockAccount(
      user: _accounts[index].user,
      password: newPassword,
    );
    notifyListeners();
    unawaited(_save());
    return true;
  }

  void resetDemoUsers() {
    _accounts = _seedAccounts();
    notifyListeners();
    unawaited(_save());
  }

  // ------------------------------------------------------------ persistence

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as List<dynamic>;
      final restored = <_MockAccount>[];
      for (final entry in decoded) {
        final map = entry as Map<String, dynamic>;
        final userMap = map['user'] as Map<String, dynamic>? ?? const {};
        final roleName = userMap['role'] as String? ?? 'doctor';
        restored.add(
          _MockAccount(
            user: AppUser(
              id: userMap['id'] as String? ?? '',
              fullName: userMap['fullName'] as String? ?? '',
              email: userMap['email'] as String? ?? '',
              role: UserRole.values.firstWhere(
                (r) => r.name == roleName,
                orElse: () => UserRole.doctor,
              ),
              isActive: userMap['isActive'] as bool? ?? true,
              createdAt:
                  DateTime.tryParse(userMap['createdAt'] as String? ?? '') ??
                  DateTime.now(),
            ),
            password: map['password'] as String? ?? '',
          ),
        );
      }
      if (restored.isNotEmpty) {
        _accounts = restored;
        notifyListeners();
      }
    } catch (_) {
      // Broken stored data must never crash startup — seed accounts apply.
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = _accounts
          .map(
            (a) => {
              'user': {
                'id': a.user.id,
                'fullName': a.user.fullName,
                'email': a.user.email,
                'role': a.user.role.name,
                'isActive': a.user.isActive,
                'createdAt': a.user.createdAt.toIso8601String(),
              },
              'password': a.password,
            },
          )
          .toList();
      await prefs.setString(_storageKey, jsonEncode(encoded));
    } catch (_) {
      // Persistence is best-effort in this phase.
    }
  }

  // ------------------------------------------------------------ auth

  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));

    final normalizedEmail = email.trim().toLowerCase();

    for (final account in _accounts) {
      if (account.user.email.toLowerCase() == normalizedEmail &&
          account.password == password) {
        if (!account.user.isActive) {
          throw Exception('This account is inactive.');
        }

        _lastSignInAt[account.user.id] = DateTime.now();
        return account.user;
      }
    }

    throw Exception('Invalid email or password.');
  }

  Future<bool> requestPasswordReset(String email) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final normalizedEmail = email.trim().toLowerCase();

    return _accounts.any(
      (account) => account.user.email.toLowerCase() == normalizedEmail,
    );
  }

  static List<_MockAccount> _seedAccounts() => [
    _MockAccount(
      user: AppUser(
        id: 'DOC-001',
        fullName: 'Dr. Sarah Ahmed',
        email: 'doctor@meditrace.com',
        role: UserRole.doctor,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
      password: 'Doctor@123',
    ),
    _MockAccount(
      user: AppUser(
        id: 'ADM-001',
        fullName: 'System Administrator',
        email: 'admin@meditrace.com',
        role: UserRole.admin,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
      password: 'Admin@123',
    ),
    _MockAccount(
      user: AppUser(
        id: 'NUR-001',
        fullName: 'Nurse Emily Carter',
        email: 'nurse@meditrace.com',
        role: UserRole.nurse,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
      password: 'Nurse@123',
    ),
    _MockAccount(
      user: AppUser(
        id: 'PHA-001',
        fullName: 'Pharmacist Omar Khalil',
        email: 'pharmacist@meditrace.com',
        role: UserRole.pharmacist,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
      password: 'Pharma@123',
    ),
  ];
}

class _MockAccount {
  final AppUser user;
  final String password;

  const _MockAccount({required this.user, required this.password});
}
