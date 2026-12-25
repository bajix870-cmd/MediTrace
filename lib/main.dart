import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/auth/auth_guard.dart';
import 'core/localization/app_language.dart';
import 'core/theme/theme_controller.dart';
import 'features/authentication/data/mock_auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ThemeController.instance.load();
  await LanguageController.instance.load();
  await MockAuthService.instance.load();
  await PermissionStore.instance.load();

  runApp(const MediTraceApp());
}
