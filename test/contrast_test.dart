import 'dart:math';

import 'package:age_calculator_hijri/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _lum(Color c) {
  double f(double v) =>
      v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double ratio(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  for (final b in Brightness.values) {
    test('WCAG AA contrast ${b.name}', () {
      final s = appTheme(b, const Color(0xFF0F766E)).colorScheme;
      // Text pairs need 4.5:1.
      final text = <String, List<Color>>{
        'onSurface/surface': [s.onSurface, s.surface],
        'onSurface/card': [s.onSurface, s.surfaceContainerLow],
        'onSurfaceVariant/surface': [s.onSurfaceVariant, s.surface],
        'onSurfaceVariant/card': [s.onSurfaceVariant, s.surfaceContainerLow],
        'onSurfaceVariant/highest': [
          s.onSurfaceVariant,
          s.surfaceContainerHighest,
        ],
        'onPrimary/primary': [s.onPrimary, s.primary],
        'onPrimary/primary+overlay': [
          s.onPrimary,
          Color.alphaBlend(s.onPrimary.withValues(alpha: 0.14), s.primary),
        ],
        'onPrimaryContainer/primaryContainer': [
          s.onPrimaryContainer,
          s.primaryContainer,
        ],
        'onTertiaryContainer/tertiaryContainer': [
          s.onTertiaryContainer,
          s.tertiaryContainer,
        ],
        'primary/surface': [s.primary, s.surface],
        'onError/error': [s.onError, s.error],
        'error/surface': [s.error, s.surface],
        'onErrorContainer/errorContainer': [
          s.onErrorContainer,
          s.errorContainer,
        ],
        'onSecondaryContainer/secondaryContainer': [
          s.onSecondaryContainer,
          s.secondaryContainer,
        ],
        'onInverseSurface/inverseSurface': [
          s.onInverseSurface,
          s.inverseSurface,
        ],
      };
      final fails = <String>[];
      text.forEach((k, v) {
        final r = ratio(v[0], v[1]);
        if (r < 4.5) fails.add('$k ${r.toStringAsFixed(2)}');
      });
      // Borders of inputs and controls need 3:1.
      final input = Color.alphaBlend(
        s.surfaceContainerHighest.withValues(alpha: 0.4),
        s.surface,
      );
      final r3 = ratio(s.outlineVariant, input);
      if (r3 < 3) fails.add('outlineVariant/input ${r3.toStringAsFixed(2)}');
      expect(fails, isEmpty);
    });
  }
}
