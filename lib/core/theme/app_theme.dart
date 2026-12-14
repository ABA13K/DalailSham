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

    final isLight = brightness == Brightness.light;
    // Light mode uses a soft neutral page so white cards and inputs read as
    // distinct surfaces; dark mode keeps the scheme's own surface.
    final surfaces = isLight
        ? scheme.copyWith(
            surface: Colors.white,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: const Color(0xFFF7F8FB),
            surfaceContainer: const Color(0xFFF1F3F7),
            surfaceContainerHigh: const Color(0xFFECEEF3),
            outlineVariant: const Color(0xFFDCE2EC),
          )
        : scheme;
    final scaffoldBackground = isLight
        ? const Color(0xFFF6F7FB)
        : scheme.surface;
    final cardColor = isLight ? Colors.white : scheme.surfaceContainerLow;

    final rounded14 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: surfaces,
      scaffoldBackgroundColor: scaffoldBackground,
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
        backgroundColor: scaffoldBackground,
        foregroundColor: surfaces.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: surfaces.onSurface,
          height: 1.2,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: surfaces.outlineVariant.withValues(
              alpha: isLight ? 0.7 : 0.35,
            ),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: surfaces.outlineVariant.withValues(alpha: isLight ? 0.8 : 0.4),
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: rounded14,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        iconColor: surfaces.onSurfaceVariant,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? Colors.white : surfaces.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: surfaces.outlineVariant.withValues(alpha: 0.8),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: surfaces.outlineVariant.withValues(alpha: 0.8),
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
            color: surfaces.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        hintStyle: TextStyle(
          color: surfaces.onSurfaceVariant.withValues(alpha: 0.72),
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
        side: BorderSide(
          color: surfaces.outlineVariant.withValues(
            alpha: isLight ? 0.7 : 0.35,
          ),
        ),
      ),
      // One button colour across the app: filled/tonal, elevated, text,
      // outlined and the floating action button.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: rounded14,
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: rounded14,
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          shape: rounded14,
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: scheme.primary.withValues(alpha: 0.5)),
          shape: rounded14,
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1F2937),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          height: 1.2,
          letterSpacing: -0.2,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        titleSmall: base.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          height: 1.25,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.5),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
        labelLarge: base.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
