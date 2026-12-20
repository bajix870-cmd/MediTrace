enum UserRole { doctor, admin }

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.doctor:
        return 'Doctor';
      case UserRole.admin:
        return 'Administrator';
    }
  }

  String get description {
    switch (this) {
      case UserRole.doctor:
        return 'Medical Staff';
      case UserRole.admin:
        return 'System Administrator';
    }
  }

  bool get isAdmin => this == UserRole.admin;

  bool get isDoctor => this == UserRole.doctor;
}
