import 'package:flutter/material.dart';

/// Brand colors from the GHERZA Specification (Section 6).
class AppColors {
  // --- SPECIFICATION LIGHT MODE ---
  static const dustyPink = Color(0xFFB05480); // Primary
  static const mauve = Color(0xFFB68DB5); // Secondary
  static const rose = Color(0xFFC27BA0); // Accent
  static const blush = Color(0xFFFBEAF1); // Soft background (chips/cards)
  static const cream = Color(0xFFFFF9FA); // Main background
  static const ink = Color(0xFF3A2535); // Main text color (deep plum)

  // --- SPECIFICATION DARK MODE (Adapted for contrast) ---
  static const darkBg = Color(0xFF1E171E); // Very dark plum/black
  static const darkCard = Color(0xFF2D2233); // Slightly lighter plum for cards
  static const darkSoft = Color(
    0xFF3B2A44,
  ); // Used for chips, secondary buttons
  static const lightPink = Color(
    0xFFE08FB4,
  ); // Lighter dusty pink for text/icons on dark
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;

  // Primary color stays the same in both, but we lighten it slightly for dark mode text
  final primary = dark ? AppColors.lightPink : AppColors.dustyPink;

  // Text color on primary buttons
  final onPrimary = dark ? AppColors.darkBg : Colors.white;

  // Backgrounds
  final surface = dark ? AppColors.darkBg : AppColors.cream;
  final onSurface = dark ? const Color(0xFFF7ECF2) : AppColors.ink;

  // Soft elements (PillChips, AppCard backgrounds)
  final soft = dark ? AppColors.darkSoft : AppColors.blush;

  final scheme = ColorScheme(
    brightness: b,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: soft,
    onPrimaryContainer: primary,
    secondary: AppColors.mauve,
    onSecondary: Colors.white,
    secondaryContainer: soft,
    onSecondaryContainer: primary,
    error: const Color(0xFFB3261E),
    onError: Colors.white,
    surface: surface,
    onSurface: onSurface,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: surface,
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      foregroundColor: onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? AppColors.darkCard : Colors.white,
      indicatorColor: soft,
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(64, 52),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(64, 52),
        side: BorderSide(color: primary),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: onPrimary,
    ),
  );
}

/// Shortcuts so screens can write context.card, context.soft ...
extension Pal on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Page background.
  Color get bg => Theme.of(this).scaffoldBackgroundColor;

  /// Errors and delete actions (lighter in dark mode so it can be read).
  Color get danger =>
      isDark ? const Color(0xFFF2B8B5) : const Color(0xFFB3261E);

  Color get card => isDark ? AppColors.darkCard : Colors.white;

  Color get soft => isDark ? AppColors.darkSoft : AppColors.blush;

  Color get border =>
      isDark ? const Color(0xFF4A3957) : const Color(0xFFF0DCE6);

  Color get muted => isDark ? const Color(0xFFB9A6B5) : const Color(0xFF7A6571);

  Color get accent => Theme.of(this).colorScheme.primary;

  Color get onAccent => Theme.of(this).colorScheme.onPrimary;

  Color get ink => Theme.of(this).colorScheme.onSurface;
}
