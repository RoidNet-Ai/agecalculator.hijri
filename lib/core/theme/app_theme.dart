import 'package:material_ui/material_ui.dart';

/// App-wide Material 3 theme. All colors and text styles come from here,
/// never hardcoded inline (RoidNet standard).
/// Moonlit identity colors (Rule 31).
class AppColors {
  static const Color moonlight = Color(0xFFF4F2FF);
  static const Color violet = Color(0xFF5B3FA6);
  static const Color silver = Color(0xFFB8BCCB);
  static const Color crescentGold = Color(0xFFC9A227);
  static const Color nightInk = Color(0xFF241E33);
  static const Color nightInkSoft = Color(0xFF4E4A5C);
  static const Color deepNight = Color(0xFF14101F);
  static const Color nightText = Color(0xFFF0EDFA);
  static const Color nightTextSoft = Color(0xFFC7C2D6);

  /// The app's single accent (the theme seed). Screens, tests, the screenshot
  /// harness and the share card all read the accent from here, so a colour
  /// change is made once; never re-declare it as a literal elsewhere.
  static const Color accent = violet;

  /// Deep end of the accent gradient (share card, hero surfaces).
  static const Color accentDeep = Color(0xFF3A2A70);

  /// Pale accent wash for captions that sit on an accent surface.
  static const Color accentMist = Color(0xFFE3DCFF);
}

ThemeData appTheme(
  Brightness brightness,
  Color seedColor, {
  bool arabic = false,
  String lang = 'en',
}) {
  final dark = brightness == Brightness.dark;
  // Seed scheme, then pin secondary text, borders and containers to
  // WCAG AA contrast (verified in test/contrast_test.dart).
  final scheme =
      ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: brightness,
      ).copyWith(
        surface: dark ? AppColors.deepNight : AppColors.moonlight,
        primary: dark ? const Color(0xFFB7A3E8) : AppColors.violet,
        onPrimary: dark ? AppColors.nightInk : Colors.white,
        secondary: AppColors.crescentGold,
        onSecondary: AppColors.nightInk,
        onSurface: dark ? AppColors.nightText : AppColors.nightInk,
        onSurfaceVariant: dark
            ? AppColors.nightTextSoft
            : AppColors.nightInkSoft,
        outline: dark ? const Color(0xFF9D97B0) : const Color(0xFF645E75),
        outlineVariant: dark
            ? const Color(0xFF6E6884)
            : const Color(0xFF7C768C),
        primaryContainer: dark ? AppColors.accentDeep : AppColors.accentMist,
        onPrimaryContainer: dark
            ? const Color(0xFFEFE9FF)
            : const Color(0xFF1D1040),
        tertiaryContainer: dark
            ? const Color(0xFF5A3E00)
            : const Color(0xFFFFDFA0),
        onTertiaryContainer: dark
            ? const Color(0xFFFFEFD0)
            : const Color(0xFF2A1B00),
      );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  // Readex Pro (Arabic + Latin) with Cairo fallback; Noto Sans for tr/fr
  // Latin Extended. Urdu needs letters Readex Pro does not carry (ٹ ڈ ڑ ھ ہ ے),
  // so ur uses Cairo, which covers the whole Urdu alphabet and the Arabic
  // block. test/urdu_glyphs_test.dart fails if any Urdu letter falls back.
  final textTheme = base.textTheme.apply(
    fontFamily: switch (lang) {
      'ur' => 'Cairo',
      'tr' || 'fr' => 'NotoSans',
      _ => 'ReadexPro',
    },
    fontFamilyFallback: const ['Cairo', 'Almarai', 'NotoSans'],
  );

  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: scheme.surface,
      surfaceTintColor: scheme.surfaceTint,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      isDense: true,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    navigationBarTheme: NavigationBarThemeData(
      labelTextStyle: WidgetStatePropertyAll(
        textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
  );
}
