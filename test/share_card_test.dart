import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:age_calculator_hijri/core/calendar/age_calculator.dart';
import 'package:age_calculator_hijri/core/l10n/strings.dart';
import 'package:age_calculator_hijri/core/share/age_card.dart';
import 'package:age_calculator_hijri/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

/// The share card is the one surface that leaves the app and lands in family
/// chats, so its colours must come from the app accent. This renders the real
/// card and reads its pixels, so the old teal palette cannot come back
/// unnoticed.
void main() {
  testWidgets('share card gradient carries the app accent', (tester) async {
    final report = AgeReport.compute(
      DateTime.utc(1993, 6, 14),
      DateTime.utc(2026, 12, 19),
    );
    expect(report, isNotNull);

    final bytes = await tester.runAsync(
      () => renderAgeCard(Strings('en'), report!),
    );
    expect(bytes, isA<Uint8List>());

    final image = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(bytes!);
      return (await codec.getNextFrame()).image;
    });
    expect(image!.width, 1080);
    expect(image.height, 1080);

    final data = await tester.runAsync(
      () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    final px = data!.buffer.asUint8List();
    int at(int x, int y) => ((y * image.width) + x) * 4;
    List<int> rgb(int i) => [px[i], px[i + 1], px[i + 2]];
    List<int> of(int color) => [
      (color >> 16) & 0xFF,
      (color >> 8) & 0xFF,
      color & 0xFF,
    ];
    bool close(List<int> a, List<int> b, [int tol = 2]) {
      for (var i = 0; i < 3; i++) {
        if ((a[i] - b[i]).abs() > tol) return false;
      }
      return true;
    }

    final accent = of(AppColors.accent.toARGB32());
    final deep = of(AppColors.accentDeep.toARGB32());

    // The gradient runs from the top-left corner to the bottom-right one.
    expect(close(rgb(at(0, 0)), accent), isTrue,
        reason: 'top-left pixel should be the app accent, '
            'got ${rgb(at(0, 0))} vs $accent');
    expect(close(rgb(at(1079, 1079)), deep), isTrue,
        reason: 'bottom-right pixel should be the deep accent, '
            'got ${rgb(at(1079, 1079))} vs $deep');

    // Nothing on the card may use the old teal palette.
    const oldTeal = [0x0F, 0x76, 0x6E];
    const oldTealDark = [0x06, 0x3B, 0x38];
    for (var y = 0; y < image.height; y += 7) {
      for (var x = 0; x < image.width; x += 7) {
        final here = rgb(at(x, y));
        if (close(here, oldTeal, 1) || close(here, oldTealDark, 1)) {
          fail('old teal palette at ($x,$y): $here');
        }
      }
    }
  });
}
