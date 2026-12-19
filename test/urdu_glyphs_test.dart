import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:age_calculator_hijri/core/theme/app_theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Urdu has seven letters Arabic fonts often leave out. If the ur theme font
/// lacks one of them the glyph comes from a fallback and the word reads wrong:
/// ہوتا without U+06C1 looks like موتا, which gets reported as a typo in text
/// that is actually correct. This test draws every Urdu letter in the font the
/// ur theme actually uses, with no fallback available, and fails if any letter
/// is drawn as the "missing glyph" box.
void main() {
  const urdu = 'ٹڈڑںھہے';
  const arabic = 'ابتثجحخدذرزسشصضطظعغفقكلمنهويءأإآةىئؤ';
  const notdefProbe = '\uE000'; // private use: never in a real font

  Future<void> load(String family, String dir, List<String> weights) async {
    final l = FontLoader(family);
    for (final w in weights) {
      final f = File('assets/fonts/$dir/$family-$w.ttf');
      if (!f.existsSync()) continue;
      l.addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
    }
    await l.load();
  }

  setUpAll(() async {
    await load('ReadexPro', 'readex', ['Regular', 'Medium', 'SemiBold', 'Bold']);
    await load('Cairo', 'cairo', ['Regular', 'Medium', 'SemiBold', 'Bold']);
    await load('Almarai', 'almarai', ['Regular', 'Bold', 'ExtraBold', 'Light']);
    final nl = FontLoader('NotoSans');
    for (final f in [
      'assets/fonts/notosans/NotoSans-Regular.ttf',
      'assets/fonts/notosans/NotoSans-Bold.ttf',
    ]) {
      nl.addFont(Future.value(ByteData.view(File(f).readAsBytesSync().buffer)));
    }
    await nl.load();
  });

  /// Ink fingerprint of one character drawn in [family] with no fallback.
  Future<int> inkHash(WidgetTester tester, String family, String ch) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: RepaintBoundary(
            key: key,
            child: Container(
              color: const Color(0xFFFFFFFF),
              width: 120,
              height: 120,
              alignment: Alignment.center,
              child: Text(
                ch,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: family,
                  fontFamilyFallback: const [],
                  fontSize: 64,
                  color: const Color(0xFF000000),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image =
        await tester.runAsync(() => boundary.toImage()) as ui.Image?;
    final data = await tester.runAsync(
      () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    final px = data!.buffer.asUint8List();
    var hash = 17;
    var ink = 0;
    for (var i = 0; i < px.length; i += 4) {
      if (px[i] < 200) {
        ink++;
        hash = (hash * 31 + i) & 0x3FFFFFFF;
      }
    }
    // A blank cell is a failure of its own: it means the glyph never drew.
    return ink == 0 ? -1 : hash;
  }

  testWidgets('the ur theme font carries every Urdu letter', (tester) async {
    final theme = appTheme(
      Brightness.light,
      AppColors.accent,
      arabic: true,
      lang: 'ur',
    );
    final family = theme.textTheme.bodyLarge!.fontFamily;
    expect(family, isNotNull,
        reason: 'the ur theme must name a font family explicitly');

    final notdef = await inkHash(tester, family!, notdefProbe);
    expect(notdef, isNot(-1),
        reason: 'the missing-glyph probe should still draw a box');

    final missing = <String>[];
    for (final ch in (urdu + arabic).split('')) {
      final h = await inkHash(tester, family, ch);
      if (h == -1 || h == notdef) missing.add(ch);
    }
    expect(
      missing,
      isEmpty,
      reason: 'these letters are drawn by a fallback, not by $family: '
          '${missing.join(' ')}',
    );
  });
}
