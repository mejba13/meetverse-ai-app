import 'package:flutter/material.dart';

abstract final class AppColors {
  // Background hierarchy
  static const ink = Color(0xFF0A0A0A);
  static const obsidian = Color(0xFF111111);
  static const carbon = Color(0xFF1A1A1A);
  static const graphite = Color(0xFF242424);
  static const slate = Color(0xFF2E2E2E);

  // Primary accent - Lime
  static const lime = Color(0xFFCAFF4B);
  static const limeDark = Color(0xFF9BCC2A);
  static const limeLight = Color(0xFFE2FF8F);

  // Secondary accent - Purple
  static const purple = Color(0xFF9B5DE5);
  static const purpleDark = Color(0xFF7B3FC5);
  static const purpleLight = Color(0xFFBB8AEF);

  // Text
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFC0C0C0);
  static const textTertiary = Color(0xFF808080);
  static const textDisabled = Color(0xFF4A4A4A);

  // Semantic
  static const success = Color(0xFF4ADE80);
  static const warning = Color(0xFFFBBF24);
  static const error = Color(0xFFEF4444);
  static const info = Color(0xFF60A5FA);

  // Border
  static const border = Color(0xFF2A2A2A);
  static const borderLight = Color(0xFF3A3A3A);
  static const borderFocus = lime;

  // Surface
  static const surface = Color(0xFF161616);
  static const surfaceHover = Color(0xFF1E1E1E);

  // Glassmorphism overlay
  static const glass = Color(0x1AFFFFFF);
  static const glassBorder = Color(0x33FFFFFF);

  // Gradients
  static const limeToPurple = LinearGradient(
    colors: [lime, purple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const limeGlow = LinearGradient(
    colors: [lime, limeDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const purpleGlow = LinearGradient(
    colors: [purple, purpleDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
