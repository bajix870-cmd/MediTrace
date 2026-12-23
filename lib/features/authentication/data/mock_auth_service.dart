import '../../../core/auth/user_role.dart';
import '../domain/entities/app_user.dart';

class MockAuthService {
  MockAuthService._();

  static final MockAuthService instance = MockAuthService._();

  final List<_MockAccount> _accounts = [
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
}

class _MockAccount {
  final AppUser user;
  final String password;

  const _MockAccount({required this.user, required this.password});
}
