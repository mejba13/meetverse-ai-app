import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract final class AppTypography {
  // Major Third scale (1.250)
  static const double _base = 16.0;

  static TextStyle get displayLarge => _jakarta(
        fontSize: _base * 3.052, // 48.83
        fontWeight: FontWeight.w700,
        height: 1.1,
      );

  static TextStyle get displayMedium => _jakarta(
        fontSize: _base * 2.441, // 39.06
        fontWeight: FontWeight.w700,
        height: 1.15,
      );

  static TextStyle get displaySmall => _jakarta(
        fontSize: _base * 1.953, // 31.25
        fontWeight: FontWeight.w600,
        height: 1.2,
      );

  static TextStyle get headlineLarge => _jakarta(
        fontSize: _base * 1.563, // 25.0
        fontWeight: FontWeight.w600,
        height: 1.25,
      );

  static TextStyle get headlineMedium => _jakarta(
        fontSize: _base * 1.25, // 20.0
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  static TextStyle get headlineSmall => _jakarta(
        fontSize: _base, // 16.0
        fontWeight: FontWeight.w600,
        height: 1.35,
      );

  static TextStyle get titleLarge => _jakarta(
        fontSize: _base * 1.25,
        fontWeight: FontWeight.w500,
        height: 1.3,
      );

  static TextStyle get titleMedium => _jakarta(
        fontSize: _base,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.15,
      );

  static TextStyle get titleSmall => _jakarta(
        fontSize: _base * 0.875,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.1,
      );

  static TextStyle get bodyLarge => _jakarta(
        fontSize: _base,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );

  static TextStyle get bodyMedium => _jakarta(
        fontSize: _base * 0.875, // 14.0
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0.1,
      );

  static TextStyle get bodySmall => _jakarta(
        fontSize: 13.0,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0.2,
      );

  static TextStyle get labelLarge => _jakarta(
        fontSize: _base * 0.875,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.1,
      );

  static TextStyle get labelMedium => _jakarta(
        fontSize: _base * 0.8,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.2,
      );

  static TextStyle get labelSmall => _jakarta(
        fontSize: 11.0,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.3,
      );

  // Monospace for captions/code
  static TextStyle get mono => GoogleFonts.jetBrainsMono(
        fontSize: _base * 0.875,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle get monoSmall => GoogleFonts.jetBrainsMono(
        fontSize: _base * 0.75,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.5,
      );

  static TextStyle _jakarta({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: AppColors.textPrimary,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: const [FontFeature.enable('kern')],
    );
  }
}
