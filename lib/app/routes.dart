import 'package:flutter/material.dart';

import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../features/patients/presentation/screens/patients_screen.dart';
import '../features/medications/presentation/screens/medications_screen.dart';
import '../features/medication_orders/presentation/screens/medication_orders_screen.dart';
import '../features/verification/presentation/screens/verification_screen.dart';
import '../features/history/presentation/screens/history_screen.dart';
import '../features/devices/presentation/screens/devices_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';

abstract final class AppRoutes {
  static const String dashboard = '/dashboard';
  static const String patients = '/patients';
  static const String medications = '/medications';
  static const String medicationOrders = '/medication-orders';
  static const String verification = '/verification';
  static const String history = '/history';
  static const String devices = '/devices';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
    dashboard: (_) => const DashboardScreen(),
    patients: (_) => const PatientsScreen(),
    medications: (_) => const MedicationsScreen(),
    medicationOrders: (_) => const MedicationOrdersScreen(),
    verification: (_) => const VerificationScreen(),
    history: (_) => const HistoryScreen(),
    devices: (_) => const DevicesScreen(),
    settings: (_) => const SettingsScreen(),
  };
}
