import 'package:flutter/material.dart';

import '../localization/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class EmptyState extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double iconSize;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
    this.iconSize = 32,
  });

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState> {
  @override
  void initState() {
    super.initState();
    LanguageController.instance.addListener(_rebuild);
  }

  @override
  void dispose() {
    LanguageController.instance.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final iconBackground = isDark ? AppColors.darkTealTint : AppColors.tealTint;

    final iconColor = isDark ? const Color(0xFF55D6C5) : AppColors.teal;

    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;

    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Container
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(AppRadius.xlarge),
              ),
              child: Icon(widget.icon, size: widget.iconSize, color: iconColor),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Title
            Text(
              widget.title.tr,
              textAlign: TextAlign.center,
              style: AppTypography.h2.copyWith(color: primaryText),
            ),

            const SizedBox(height: AppSpacing.sm),

            // Description
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Text(
                widget.description.tr,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: secondaryText,
                  height: 1.6,
                ),
              ),
            ),

            // Optional Action Button
            if (widget.actionLabel != null && widget.onAction != null) ...[
              const SizedBox(height: AppSpacing.xxl),

              FilledButton.icon(
                onPressed: widget.onAction,
                icon: const Icon(Icons.add, size: 18),
                label: Text(widget.actionLabel!.tr),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
