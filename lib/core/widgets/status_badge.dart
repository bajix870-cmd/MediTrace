import 'package:flutter/material.dart';

import '../localization/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum StatusType { success, warning, error, neutral, info }

class StatusBadge extends StatefulWidget {
  final String label;
  final StatusType type;
  final IconData? icon;
  final bool showIcon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
    this.icon,
    this.showIcon = true,
  });

  @override
  State<StatusBadge> createState() => _StatusBadgeState();
}

class _StatusBadgeState extends State<StatusBadge> {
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

  bool _isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  Color _getColor(BuildContext context) {
    final isDark = _isDark(context);

    switch (widget.type) {
      case StatusType.success:
        return isDark ? const Color(0xFF55C99A) : AppColors.success;

      case StatusType.warning:
        return isDark ? const Color(0xFFF2BE62) : AppColors.warning;

      case StatusType.error:
        return isDark ? const Color(0xFFFF777F) : AppColors.error;

      case StatusType.neutral:
        return isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

      case StatusType.info:
        return isDark ? const Color(0xFF55CFC0) : AppColors.teal;
    }
  }

  IconData get _icon {
    if (widget.icon != null) return widget.icon!;

    switch (widget.type) {
      case StatusType.success:
        return Icons.check_circle_outline;

      case StatusType.warning:
        return Icons.warning_amber_rounded;

      case StatusType.error:
        return Icons.cancel_outlined;

      case StatusType.neutral:
        return Icons.info_outline;

      case StatusType.info:
        return Icons.sync;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor(context);
    final isDark = _isDark(context);

    final backgroundColor = color.withValues(alpha: isDark ? 0.15 : 0.09);

    final borderColor = color.withValues(alpha: isDark ? 0.30 : 0.18);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showIcon) ...[
            Icon(_icon, size: 14, color: color),
            const SizedBox(width: 6),
          ],

          Text(
            widget.label.tr,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }
}
