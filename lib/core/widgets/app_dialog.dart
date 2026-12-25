import 'package:flutter/material.dart';

import '../localization/app_language.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum AppDialogType { success, warning, error, info }

class AppDialog {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String message,
    required AppDialogType type,
    String confirmLabel = 'OK',
    String? cancelLabel,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _AppDialogContent(
          title: title,
          message: message,
          type: type,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          onConfirm: onConfirm,
          onCancel: onCancel,
        );
      },
    );
  }
}

class _AppDialogContent extends StatelessWidget {
  final String title;
  final String message;
  final AppDialogType type;
  final String confirmLabel;
  final String? cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const _AppDialogContent({
    required this.title,
    required this.message,
    required this.type,
    required this.confirmLabel,
    this.cancelLabel,
    this.onConfirm,
    this.onCancel,
  });

  Color _getColor(bool isDark) {
    switch (type) {
      case AppDialogType.success:
        return isDark ? const Color(0xFF55C99A) : AppColors.success;

      case AppDialogType.warning:
        return isDark ? const Color(0xFFF2BE62) : AppColors.warning;

      case AppDialogType.error:
        return isDark ? const Color(0xFFFF777F) : AppColors.error;

      case AppDialogType.info:
        return isDark ? const Color(0xFF55CFC0) : AppColors.teal;
    }
  }

  IconData get _icon {
    switch (type) {
      case AppDialogType.success:
        return Icons.check_circle_outline_rounded;

      case AppDialogType.warning:
        return Icons.warning_amber_rounded;

      case AppDialogType.error:
        return Icons.error_outline_rounded;

      case AppDialogType.info:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dialogColor = isDark ? AppColors.darkSurface : AppColors.surface;

    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;

    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    final accentColor = _getColor(isDark);

    return Dialog(
      backgroundColor: dialogColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: BorderSide(color: borderColor),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Dialog Icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: isDark ? 0.16 : 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Icon(_icon, size: 32, color: accentColor),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Title
              Text(
                title.tr,
                textAlign: TextAlign.center,
                style: AppTypography.h2.copyWith(color: primaryText),
              ),

              const SizedBox(height: AppSpacing.sm),

              // Message
              Text(
                message.tr,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: secondaryText,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // Action Buttons
              Row(
                children: [
                  if (cancelLabel != null) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onCancel?.call();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryText,
                          side: BorderSide(color: borderColor),
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.medium,
                            ),
                          ),
                        ),
                        child: Text(cancelLabel!.tr),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],

                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onConfirm?.call();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                      child: Text(confirmLabel.tr),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
