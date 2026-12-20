import 'package:flutter/material.dart';

abstract final class AppColors {
  // --------------------------------------------------
  // LIGHT THEME
  // --------------------------------------------------

  // Main backgrounds
  static const Color canvas = Color(0xFFEDF2EF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color subtle = Color(0xFFE3EBE7);
  static const Color border = Color(0xFFCDDAD4);

  // Text
  static const Color textPrimary = Color(0xFF1B3033);
  static const Color textSecondary = Color(0xFF687D76);

  // --------------------------------------------------
  // DARK THEME
  // --------------------------------------------------

  static const Color darkCanvas = Color(0xFF101F22);
  static const Color darkSurface = Color(0xFF192D30);
  static const Color darkSubtle = Color(0xFF233B3D);
  static const Color darkBorder = Color(0xFF344E4F);

  static const Color darkTextPrimary = Color(0xFFE7F0ED);
  static const Color darkTextSecondary = Color(0xFFA8BBB5);

  // --------------------------------------------------
  // BRAND IDENTITY
  // --------------------------------------------------

  static const Color navy = Color(0xFF173F46);
  static const Color navyLight = Color(0xFF204D50);

  static const Color teal = Color(0xFF379889);
  static const Color tealTint = Color(0xFFDDEFEA);

  // --------------------------------------------------
  // DARK BRAND
  // --------------------------------------------------

  static const Color darkTealTint = Color(0xFF234542);

  // --------------------------------------------------
  // CLINICAL STATUS
  // --------------------------------------------------

  static const Color success = Color(0xFF2F805B);
  static const Color warning = Color(0xFFC58A32);
  static const Color error = Color(0xFFCF5960);

  // --------------------------------------------------
  // UTILITY
  // --------------------------------------------------

  static const Color white = Colors.white;
  static const Color black = Colors.black;
}
