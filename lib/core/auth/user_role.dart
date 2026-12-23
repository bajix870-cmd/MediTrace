enum UserRole { doctor, admin, nurse, pharmacist }

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.doctor:
        return 'Doctor';
      case UserRole.admin:
        return 'Administrator';
      case UserRole.nurse:
        return 'Nurse';
      case UserRole.pharmacist:
        return 'Pharmacist';
    }
  }

  String get description {
    switch (this) {
      case UserRole.doctor:
        return 'Medical Staff';
      case UserRole.admin:
        return 'System Administrator';
      case UserRole.nurse:
        return 'Bedside Medication Administration';
      case UserRole.pharmacist:
        return 'Pharmacy & Dispensing';
    }
  }

  bool get isAdmin => this == UserRole.admin;

  bool get isDoctor => this == UserRole.doctor;

  bool get isNurse => this == UserRole.nurse;

  bool get isPharmacist => this == UserRole.pharmacist;
}
