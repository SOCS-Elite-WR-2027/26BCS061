import 'package:flutter/material.dart';

/// Calm, welcoming colour palette for BoundaryBuddy.
///
/// Uses soft sage/teal primaries and warm neutrals instead of harsh
/// red/green pass-fail tones to support non-judgmental feedback.
abstract final class AppColors {
  // Light theme palette
  static const Color lightPrimary = Color(0xFF2F6F6D);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFD2EBE9);
  static const Color lightOnPrimaryContainer = Color(0xFF0E3332);

  static const Color lightSecondary = Color(0xFF5C6B8A);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFE0E6F5);
  static const Color lightOnSecondaryContainer = Color(0xFF1B2740);

  static const Color lightTertiary = Color(0xFF8C6D4F);
  static const Color lightOnTertiary = Color(0xFFFFFFFF);
  static const Color lightTertiaryContainer = Color(0xFFF5E6D6);
  static const Color lightOnTertiaryContainer = Color(0xFF332110);

  static const Color lightBackground = Color(0xFFF7F6F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFECEAE3);
  static const Color lightOnSurface = Color(0xFF1E2524);
  static const Color lightOnSurfaceVariant = Color(0xFF4F5957);
  static const Color lightOutline = Color(0xFFC5CCC9);

  // Dark theme palette
  static const Color darkPrimary = Color(0xFF86CBC8);
  static const Color darkOnPrimary = Color(0xFF0A3736);
  static const Color darkPrimaryContainer = Color(0xFF1B4F4D);
  static const Color darkOnPrimaryContainer = Color(0xFFD2EBE9);

  static const Color darkSecondary = Color(0xFFB5C3E3);
  static const Color darkOnSecondary = Color(0xFF22304D);
  static const Color darkSecondaryContainer = Color(0xFF394764);
  static const Color darkOnSecondaryContainer = Color(0xFFE0E6F5);

  static const Color darkTertiary = Color(0xFFE2C1A1);
  static const Color darkOnTertiary = Color(0xFF432D19);
  static const Color darkTertiaryContainer = Color(0xFF5D432B);
  static const Color darkOnTertiaryContainer = Color(0xFFF5E6D6);

  static const Color darkBackground = Color(0xFF131918);
  static const Color darkSurface = Color(0xFF1B2221);
  static const Color darkSurfaceVariant = Color(0xFF273130);
  static const Color darkOnSurface = Color(0xFFE4ECEA);
  static const Color darkOnSurfaceVariant = Color(0xFFB2BFBD);
  static const Color darkOutline = Color(0xFF3F4C4A);

  // Supportive feedback accents (non-judgmental)
  static const Color feedbackStrong = Color(0xFF3C7A68);
  static const Color feedbackReflect = Color(0xFF8A6A3E);
  static const Color feedbackSupport = Color(0xFF4C6B94);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: lightPrimary,
    onPrimary: lightOnPrimary,
    primaryContainer: lightPrimaryContainer,
    onPrimaryContainer: lightOnPrimaryContainer,
    secondary: lightSecondary,
    onSecondary: lightOnSecondary,
    secondaryContainer: lightSecondaryContainer,
    onSecondaryContainer: lightOnSecondaryContainer,
    tertiary: lightTertiary,
    onTertiary: lightOnTertiary,
    tertiaryContainer: lightTertiaryContainer,
    onTertiaryContainer: lightOnTertiaryContainer,
    error: Color(0xFF9C4B47),
    onError: Color(0xFFFFFFFF),
    surface: lightSurface,
    onSurface: lightOnSurface,
    onSurfaceVariant: lightOnSurfaceVariant,
    surfaceContainerHighest: lightSurfaceVariant,
    outline: lightOutline,
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: darkPrimary,
    onPrimary: darkOnPrimary,
    primaryContainer: darkPrimaryContainer,
    onPrimaryContainer: darkOnPrimaryContainer,
    secondary: darkSecondary,
    onSecondary: darkOnSecondary,
    secondaryContainer: darkSecondaryContainer,
    onSecondaryContainer: darkOnSecondaryContainer,
    tertiary: darkTertiary,
    onTertiary: darkOnTertiary,
    tertiaryContainer: darkTertiaryContainer,
    onTertiaryContainer: darkOnTertiaryContainer,
    error: Color(0xFFE5A19D),
    onError: Color(0xFF4A1816),
    surface: darkSurface,
    onSurface: darkOnSurface,
    onSurfaceVariant: darkOnSurfaceVariant,
    surfaceContainerHighest: darkSurfaceVariant,
    outline: darkOutline,
  );
}
