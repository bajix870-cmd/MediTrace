import 'package:flutter/material.dart';

import '../features/authentication/presentation/screens/users_permissions_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../features/history/presentation/screens/history_screen.dart';
import '../features/medication_orders/presentation/screens/medication_orders_screen.dart';
import '../features/medication_tracking/presentation/screens/medication_tracking_screen.dart';
import '../features/medications/presentation/screens/medications_screen.dart';
import '../features/patients/presentation/screens/patients_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/wristbands/presentation/screens/wristbands_screen.dart';

abstract final class AppRoutes {
  static const String dashboard = '/dashboard';
  static const String patients = '/patients';
  static const String medications = '/medications';
  static const String medicationOrders = '/medication-orders';
  static const String medicationTracking = '/medication-tracking';
  static const String history = '/history';
  static const String wristbands = '/wristbands';
  static const String usersPermissions = '/users-permissions';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
    dashboard: (_) => const DashboardScreen(),
    patients: (_) => const PatientsScreen(),
    medications: (_) => const MedicationsScreen(),
    medicationOrders: (_) => const MedicationOrdersScreen(),
    medicationTracking: (_) => const MedicationTrackingScreen(),
    history: (_) => const HistoryScreen(),
    wristbands: (_) => const WristbandsScreen(),
    usersPermissions: (_) => const UsersPermissionsScreen(),
    settings: (_) => const SettingsScreen(),
  };
}
