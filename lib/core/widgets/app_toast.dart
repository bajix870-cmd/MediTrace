import 'package:flutter/material.dart';

import '../localization/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum ToastType { success, error, warning, info }

abstract final class AppToast {
  static void show(
    BuildContext context, {
    required String message,
    ToastType type = ToastType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: _ToastContent(message: message, type: type, isDark: isDark),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.navy,
          elevation: 4,
          duration: duration,
          margin: const EdgeInsets.all(AppSpacing.xxl),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
            side: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.navyLight,
            ),
          ),
        ),
      );
  }
}

class _ToastContent extends StatelessWidget {
  final String message;
  final ToastType type;
  final bool isDark;

  const _ToastContent({
    required this.message,
    required this.type,
    required this.isDark,
  });

  Color get _color {
    switch (type) {
      case ToastType.success:
        return isDark ? const Color(0xFF55C99A) : AppColors.success;

      case ToastType.error:
        return isDark ? const Color(0xFFFF777F) : AppColors.error;

      case ToastType.warning:
        return isDark ? const Color(0xFFF2BE62) : AppColors.warning;

      case ToastType.info:
        return isDark ? const Color(0xFF55CFC0) : AppColors.teal;
    }
  }

  IconData get _icon {
    switch (type) {
      case ToastType.success:
        return Icons.check_circle_outline_rounded;

      case ToastType.error:
        return Icons.error_outline_rounded;

      case ToastType.warning:
        return Icons.warning_amber_rounded;

      case ToastType.info:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(_icon, color: _color, size: 22),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            message.tr,
            style: TextStyle(
              color: isDark ? AppColors.darkTextPrimary : Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
