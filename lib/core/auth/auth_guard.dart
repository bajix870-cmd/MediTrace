import '../../features/authentication/domain/entities/app_user.dart';
import 'auth_controller.dart';
import 'user_role.dart';

enum Permission {
  viewDashboard,

  viewPatients,
  createPatient,
  updatePatient,
  deletePatient,

  viewMedications,
  manageMedications,

  viewMedicationOrders,
  createMedicationOrder,
  manageMedicationOrders,
  dispenseMedication,

  verifyMedication,
  administerMedication,

  viewHistory,

  manageDevices,

  manageSettings,
}

abstract final class AuthGuard {
  static bool get isAuthenticated {
    return AuthController.instance.isAuthenticated;
  }

  static AppUser? get currentUser {
    return AuthController.instance.currentUser;
  }

  static bool get hasActiveAccount {
    final user = currentUser;
    return user != null && user.isActive;
  }

  static bool hasRole(UserRole role) {
    return currentUser?.role == role;
  }

  static bool get isAdmin {
    return hasRole(UserRole.admin);
  }

  static bool get isDoctor {
    return hasRole(UserRole.doctor);
  }

  static bool get isNurse {
    return hasRole(UserRole.nurse);
  }

  static bool get isPharmacist {
    return hasRole(UserRole.pharmacist);
  }

  static bool canAccess(List<UserRole> allowedRoles) {
    final user = currentUser;

    if (user == null || !user.isActive) {
      return false;
    }

    return allowedRoles.contains(user.role);
  }

  static bool can(Permission permission) {
    final user = currentUser;

    if (user == null || !user.isActive) {
      return false;
    }

    return switch (user.role) {
      UserRole.admin => true,
      UserRole.doctor => _doctorPermissions.contains(permission),
      UserRole.nurse => _nursePermissions.contains(permission),
      UserRole.pharmacist => _pharmacistPermissions.contains(permission),
    };
  }

  static bool canAny(List<Permission> permissions) {
    return permissions.any(can);
  }

  static bool canAll(List<Permission> permissions) {
    return permissions.every(can);
  }

  static const Set<Permission> _doctorPermissions = {
    Permission.viewDashboard,

    Permission.viewPatients,
    Permission.createPatient,
    Permission.updatePatient,

    Permission.viewMedications,

    Permission.viewMedicationOrders,
    Permission.createMedicationOrder,

    Permission.verifyMedication,

    Permission.viewHistory,
  };

  static const Set<Permission> _nursePermissions = {
    Permission.viewDashboard,

    Permission.viewPatients,

    Permission.verifyMedication,
    Permission.administerMedication,

    Permission.viewHistory,
  };

  static const Set<Permission> _pharmacistPermissions = {
    Permission.viewDashboard,

    Permission.viewMedications,
    Permission.manageMedications,

    Permission.viewMedicationOrders,
    Permission.dispenseMedication,

    Permission.viewHistory,
  };
}
