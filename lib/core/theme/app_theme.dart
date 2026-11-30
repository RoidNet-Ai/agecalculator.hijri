import 'package:material_ui/material_ui.dart';

/// App-wide Material 3 theme. All colors and text styles come from here,
/// never hardcoded inline (RoidNet standard).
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
        onSurface: dark ? const Color(0xFFF2F7F6) : const Color(0xFF0B1514),
        onSurfaceVariant: dark
            ? const Color(0xFFD3DEDC)
            : const Color(0xFF34423F),
        outline: dark ? const Color(0xFF9DB0AD) : const Color(0xFF55645F),
        outlineVariant: dark
            ? const Color(0xFF6C7F7B)
            : const Color(0xFF72827E),
        primaryContainer: dark
            ? const Color(0xFF0B4F49)
            : const Color(0xFFB9F0E6),
        onPrimaryContainer: dark
            ? const Color(0xFFE3FBF6)
            : const Color(0xFF00201C),
        tertiaryContainer: dark
            ? const Color(0xFF5A3E00)
            : const Color(0xFFFFDFA0),
        onTertiaryContainer: dark
            ? const Color(0xFFFFEFD0)
            : const Color(0xFF2A1B00),
      );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  // Almarai (OFL) is the brand font in both languages.
  final textTheme = base.textTheme.apply(
    fontFamily: (lang == 'tr' || lang == 'fr') ? 'NotoSans' : 'Almarai',
  );

  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: textTheme,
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
