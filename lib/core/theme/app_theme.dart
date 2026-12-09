import 'package:flutter/material.dart';

import '../animation/app_motion.dart';

/// Material 3 theme with brand colors, shared by light and dark modes.
class AppTheme {
  AppTheme._();

  /// Brand color, also used as the splash background.
  static const Color brand = Color(0xFF0D6EFD);

  /// Darker brand tone for the splash gradient.
  static const Color brandDeep = Color(0xFF052A63);

  /// The button fill in light mode.
  static const Color buttonColor = Color(0xFF1E458B);

  static ThemeData get light => _base(Brightness.light);

  static ThemeData get dark => _base(Brightness.dark);

  /// Arabic reads in Tajawal; English reads in Cairo.
  static ThemeData lightFor(String languageCode) =>
      _base(Brightness.light, fontFamily: _fontFor(languageCode));

  static ThemeData darkFor(String languageCode) =>
      _base(Brightness.dark, fontFamily: _fontFor(languageCode));

  static String _fontFor(String languageCode) =>
      languageCode == 'en' ? 'Cairo' : 'Tajawal';

  static ThemeData _base(
    Brightness brightness, {
    String fontFamily = 'Tajawal',
  }) {
    // Light mode paints buttons and primary surfaces in the deep navy brand
    // colour. Dark mode keeps the seed-derived light primary with its dark
    // `onPrimary`, so buttons read against the dark surface instead of sinking
    // into it.
    final scheme = brightness == Brightness.light
        ? ColorScheme.fromSeed(
            seedColor: brand,
            brightness: brightness,
          ).copyWith(primary: buttonColor, onPrimary: Colors.white)
        : ColorScheme.fromSeed(seedColor: brand, brightness: brightness);
    // Light mode sits on a bright white page instead of Material's tinted
    // surface; the container tones stay slightly shaded so cards still read.
    final surfaces = brightness == Brightness.light
        ? scheme.copyWith(surface: Colors.white)
        : scheme;
    return ThemeData(
      useMaterial3: true,
      colorScheme: surfaces,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? Colors.white
          : null,
      fontFamily: fontFamily,
      // Every route fades in with a short upward slide instead of snapping.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: surfaces.surface,
        foregroundColor: surfaces.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaces.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: surfaces.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: surfaces.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: surfaces.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: surfaces.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: surfaces.error, width: 1.6),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: surfaces.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        hintStyle: TextStyle(
          color: surfaces.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        labelStyle: TextStyle(color: surfaces.onSurfaceVariant),
        floatingLabelStyle: TextStyle(
          color: surfaces.primary,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: surfaces.onSurfaceVariant,
        suffixIconColor: surfaces.onSurfaceVariant,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      // One button colour across the app: filled/tonal, elevated, text,
      // outlined and the floating action button.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
