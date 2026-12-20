import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get lightTheme {
    return _buildTheme(
      brightness: Brightness.light,
      scaffoldBackground: AppColors.canvas,
      surface: AppColors.surface,
      textPrimary: AppColors.textPrimary,
      textSecondary: AppColors.textSecondary,
      border: AppColors.border,
    );
  }

  static ThemeData get darkTheme {
    return _buildTheme(
      brightness: Brightness.dark,
      scaffoldBackground: AppColors.darkCanvas,
      surface: AppColors.darkSurface,
      textPrimary: AppColors.darkTextPrimary,
      textSecondary: AppColors.darkTextSecondary,
      border: AppColors.darkBorder,
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color scaffoldBackground,
    required Color surface,
    required Color textPrimary,
    required Color textSecondary,
    required Color border,
  }) {
    final isDark = brightness == Brightness.dark;

    final backgroundSubtle = isDark ? AppColors.darkSubtle : AppColors.subtle;

    final selectionColor = isDark ? AppColors.darkTealTint : AppColors.tealTint;

    final defaultTextTheme = ThemeData(
      brightness: brightness,
      fontFamily: 'Inter',
    ).textTheme.apply(bodyColor: textPrimary, displayColor: textPrimary);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.teal,
      onPrimary: AppColors.navy,
      secondary: AppColors.teal,
      onSecondary: AppColors.navy,
      error: AppColors.error,
      onError: AppColors.white,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: border,
      outlineVariant: border,
      surfaceTint: AppColors.teal,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: scaffoldBackground,

      disabledColor: textSecondary.withValues(alpha: 0.55),

      // TEXT THEME
      textTheme: defaultTextTheme.copyWith(
        headlineLarge: AppTypography.h1.copyWith(color: textPrimary),
        headlineMedium: AppTypography.h2.copyWith(color: textPrimary),
        headlineSmall: AppTypography.h3.copyWith(color: textPrimary),
        titleLarge: defaultTextTheme.titleLarge?.copyWith(color: textPrimary),
        titleMedium: defaultTextTheme.titleMedium?.copyWith(color: textPrimary),
        titleSmall: defaultTextTheme.titleSmall?.copyWith(color: textPrimary),
        bodyLarge: AppTypography.body.copyWith(color: textPrimary),
        bodyMedium: AppTypography.body.copyWith(color: textPrimary),
        bodySmall: AppTypography.small.copyWith(color: textSecondary),
        labelLarge: AppTypography.label.copyWith(color: textPrimary),
        labelMedium: defaultTextTheme.labelMedium?.copyWith(
          color: textSecondary,
        ),
        labelSmall: defaultTextTheme.labelSmall?.copyWith(color: textSecondary),
      ),

      // ICONS
      iconTheme: IconThemeData(color: textSecondary, size: 20),

      primaryIconTheme: const IconThemeData(color: AppColors.white),

      // CARDS
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          side: BorderSide(color: border),
        ),
      ),

      // DIVIDERS
      dividerColor: border,

      // INPUT FIELDS
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: backgroundSubtle,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: TextStyle(color: textSecondary, fontSize: 14),
        labelStyle: TextStyle(color: textSecondary, fontSize: 14),
        floatingLabelStyle: const TextStyle(
          color: AppColors.teal,
          fontWeight: FontWeight.w500,
        ),
        helperStyle: TextStyle(color: textSecondary, fontSize: 12),
        errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),

      // BUTTONS
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: AppColors.navy,
          disabledBackgroundColor: backgroundSubtle,
          disabledForegroundColor: textSecondary,
          elevation: 0,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: BorderSide(color: border),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.teal,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
        ),
      ),

      // SWITCHES
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.white;
          }

          return isDark ? AppColors.darkTextSecondary : AppColors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.teal;
          }

          return isDark ? AppColors.darkBorder : AppColors.border;
        }),
      ),

      // CHECKBOXES
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.teal;
          }

          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.white),
        side: BorderSide(color: textSecondary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),

      // RADIO BUTTONS
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.teal;
          }

          return textSecondary;
        }),
      ),

      // APP BAR
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),

      // DIALOGS
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
        contentTextStyle: TextStyle(
          color: textSecondary,
          fontSize: 14,
          fontFamily: 'Inter',
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          side: BorderSide(color: border),
        ),
      ),

      // POPUP MENUS
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        textStyle: TextStyle(
          color: textPrimary,
          fontSize: 14,
          fontFamily: 'Inter',
        ),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          side: BorderSide(color: border),
        ),
      ),

      // BOTTOM SHEETS
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.large),
          ),
        ),
      ),

      // SNACKBARS
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.darkSubtle : AppColors.navy,
        contentTextStyle: const TextStyle(
          color: AppColors.white,
          fontFamily: 'Inter',
          fontSize: 14,
        ),
        actionTextColor: AppColors.teal,
        behavior: SnackBarBehavior.floating,
      ),

      // TOOLTIP
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSubtle : AppColors.navy,
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        textStyle: const TextStyle(
          color: AppColors.white,
          fontSize: 12,
          fontFamily: 'Inter',
        ),
      ),

      // PROGRESS INDICATORS
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.teal,
        linearTrackColor: backgroundSubtle,
      ),

      // DATA TABLES
      dataTableTheme: DataTableThemeData(
        headingTextStyle: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 13,
          fontFamily: 'Inter',
        ),
        dataTextStyle: TextStyle(
          color: textSecondary,
          fontSize: 13,
          fontFamily: 'Inter',
        ),
        dividerThickness: 1,
        decoration: BoxDecoration(color: surface),
      ),

      // TAB BAR
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.teal,
        unselectedLabelColor: textSecondary,
        indicatorColor: AppColors.teal,
        dividerColor: border,
        labelStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w500,
        ),
      ),

      // TEXT SELECTION
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.teal,
        selectionColor: selectionColor,
        selectionHandleColor: AppColors.teal,
      ),
    );
  }
}
