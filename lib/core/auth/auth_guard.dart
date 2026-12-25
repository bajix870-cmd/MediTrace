import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/authentication/domain/entities/app_user.dart';
import '../localization/app_language.dart';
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

  manageWristbands,

  manageUsers,
  manageSettings,
}

extension PermissionX on Permission {
  String get label {
    if (LanguageController.instance.isArabic) {
      return switch (this) {
        Permission.viewDashboard => 'عرض لوحة التحكم',
        Permission.viewPatients => 'عرض المرضى',
        Permission.createPatient => 'إنشاء مرضى',
        Permission.updatePatient => 'تعديل المرضى',
        Permission.deletePatient => 'حذف المرضى',
        Permission.viewMedications => 'عرض الأدوية',
        Permission.manageMedications => 'إدارة الأدوية والمخزون',
        Permission.viewMedicationOrders => 'عرض أوامر الأدوية',
        Permission.createMedicationOrder => 'إنشاء أوامر أدوية',
        Permission.manageMedicationOrders => 'إدارة أوامر الأدوية',
        Permission.dispenseMedication => 'صرف / تأكيد أوامر الصيدلية',
        Permission.verifyMedication => 'تتبع علاجات الأدوية',
        Permission.administerMedication => 'إعطاء الدواء',
        Permission.viewHistory => 'عرض السجل',
        Permission.manageWristbands => 'إدارة الأساور الذكية',
        Permission.manageUsers => 'إدارة المستخدمين والصلاحيات',
        Permission.manageSettings => 'إدارة الإعدادات',
      };
    }
    switch (this) {
      case Permission.viewDashboard:
        return 'View dashboard';
      case Permission.viewPatients:
        return 'View patients';
      case Permission.createPatient:
        return 'Create patients';
      case Permission.updatePatient:
        return 'Edit patients';
      case Permission.deletePatient:
        return 'Delete patients';
      case Permission.viewMedications:
        return 'View medications';
      case Permission.manageMedications:
        return 'Manage medications & stock';
      case Permission.viewMedicationOrders:
        return 'View medication orders';
      case Permission.createMedicationOrder:
        return 'Create medication orders';
      case Permission.manageMedicationOrders:
        return 'Manage medication orders';
      case Permission.dispenseMedication:
        return 'Dispense / confirm pharmacy orders';
      case Permission.verifyMedication:
        return 'Track medication treatments';
      case Permission.administerMedication:
        return 'Administer medication';
      case Permission.viewHistory:
        return 'View history';
      case Permission.manageWristbands:
        return 'Manage smart wristbands';
      case Permission.manageUsers:
        return 'Manage users & permissions';
      case Permission.manageSettings:
        return 'Manage settings';
    }
  }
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

    // Administrator keeps full system access. The clinical steps in
    // the tracking workflow are additionally gated to their roles in
    // the UI (doctor prescribes, pharmacist confirms, nurse gives).
    if (user.role == UserRole.admin) return true;

    return PermissionStore.instance
        .permissionsFor(user.role)
        .contains(permission);
  }

  static bool canAny(List<Permission> permissions) {
    return permissions.any(can);
  }

  static bool canAll(List<Permission> permissions) {
    return permissions.every(can);
  }

  /// Factory-default permission sets per role (before admin edits).
  static Set<Permission> defaultsFor(UserRole role) {
    return switch (role) {
      UserRole.admin => Permission.values.toSet(),
      UserRole.doctor => _doctorPermissions,
      UserRole.nurse => _nursePermissions,
      UserRole.pharmacist => _pharmacistPermissions,
    };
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

    // The pharmacist works inside medication tracking too (confirming
    // availability), so tracking must be visible to this role.
    Permission.verifyMedication,

    Permission.viewHistory,
  };
}

/// Administrator-editable per-role permission overrides, persisted on
/// this device (the backend will own this table in a later phase).
/// Edited from the Users & Permissions screen; applies immediately.
class PermissionStore extends ChangeNotifier {
  PermissionStore._();

  static final PermissionStore instance = PermissionStore._();

  static const _storageKey = 'medi_trace_role_permissions_v1';

  /// Clinical-step permissions may only belong to their own role.
  static const _clinicalOwners = <Permission, UserRole>{
    Permission.createMedicationOrder: UserRole.doctor,
    Permission.dispenseMedication: UserRole.pharmacist,
    Permission.administerMedication: UserRole.nurse,
  };

  final Map<UserRole, Set<Permission>> _overrides = {};

  Set<Permission> permissionsFor(UserRole role) {
    if (role == UserRole.admin) return Permission.values.toSet();
    return _overrides[role] ?? AuthGuard.defaultsFor(role);
  }

  bool isModified(UserRole role) =>
      _overrides.containsKey(role) &&
      !_setsEqual(_overrides[role]!, AuthGuard.defaultsFor(role));

  bool _setsEqual(Set<Permission> a, Set<Permission> b) =>
      a.length == b.length && a.containsAll(b);

  void setPermissions(UserRole role, Set<Permission> permissions) {
    if (role == UserRole.admin) return; // fixed: full access
    final allowed = Set<Permission>.of(permissions);
    for (final entry in _clinicalOwners.entries) {
      if (role != entry.value) allowed.remove(entry.key);
    }
    _overrides[role] = allowed;
    notifyListeners();
    unawaited(_save());
  }

  void toggle(UserRole role, Permission permission, bool granted) {
    final current = Set<Permission>.of(permissionsFor(role));
    if (granted) {
      current.add(permission);
    } else {
      current.remove(permission);
    }
    setPermissions(role, current);
  }

  void resetRole(UserRole role) {
    if (role == UserRole.admin) return;
    _overrides.remove(role);
    notifyListeners();
    unawaited(_save());
  }

  void resetAll() {
    _overrides.clear();
    notifyListeners();
    unawaited(_save());
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _overrides.clear();
      for (final entry in decoded.entries) {
        final role = UserRole.values.firstWhere(
          (r) => r.name == entry.key,
          orElse: () => UserRole.doctor,
        );
        if (role == UserRole.admin) continue;
        final names = ((entry.value as List?) ?? const [])
            .map((e) => e.toString())
            .toSet();
        _overrides[role] = {
          for (final p in Permission.values)
            if (names.contains(p.name)) p,
        };
      }
      notifyListeners();
    } catch (_) {
      // Broken stored data must never crash startup — defaults apply.
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = {
        for (final entry in _overrides.entries)
          entry.key.name: entry.value.map((p) => p.name).toList(),
      };
      await prefs.setString(_storageKey, jsonEncode(encoded));
    } catch (_) {
      // Persistence is best-effort in this phase.
    }
  }
}
