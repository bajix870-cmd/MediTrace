import 'package:flutter/material.dart';

import '../../../../core/widgets/medi_trace_logo.dart';
import '../../../../core/theme/app_colors.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({
    super.key,
    this.title = 'Welcome to MediTrace',
    this.subtitle = 'Healthcare Management & Verification System',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final brandTextColor = isDark ? Colors.white : AppColors.navy;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // MediTrace Custom Icon
        const MediTraceIcon(width: 68),

        const SizedBox(height: 20),

        // MediTrace Wordmark
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Medi',
                style: TextStyle(
                  color: brandTextColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const TextSpan(
                text: 'Trace',
                style: TextStyle(
                  color: AppColors.teal,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          style: theme.textTheme.headlineMedium?.copyWith(letterSpacing: -0.7),
        ),

        const SizedBox(height: 8),

        // Header Title
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),

        const SizedBox(height: 6),

        // Header Subtitle
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
