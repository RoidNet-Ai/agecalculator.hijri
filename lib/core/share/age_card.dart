import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:share_plus/share_plus.dart';

import '../calendar/age_calculator.dart';
import '../theme/app_theme.dart';
import '../l10n/strings.dart';

/// Draws a square age card and returns PNG bytes. Drawn directly on a
/// canvas, so it needs no widget in the tree.
Future<Uint8List> renderAgeCard(Strings s, AgeReport report) async {
  const size = 1080.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));
  final dir = s.isRtl ? TextDirection.rtl : TextDirection.ltr;

  final bg = Paint()
    ..shader = ui.Gradient.linear(Offset.zero, const Offset(size, size), const [
      AppColors.accent,
      AppColors.accentDeep,
    ]);
  canvas.drawRect(const Rect.fromLTWH(0, 0, size, size), bg);

  void text(
    String value,
    double y,
    double fontSize,
    Color color, {
    FontWeight weight = FontWeight.w700,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: 'Almarai',
          fontSize: fontSize,
          color: color,
          fontWeight: weight,
        ),
      ),
      textDirection: dir,
      textAlign: TextAlign.center,
      maxLines: 2,
    )..layout(maxWidth: size - 160);
    tp.paint(canvas, Offset((size - tp.width) / 2, y));
  }

  const white = Color(0xFFFFFFFF);
  const gold = Color(0xFFFFCD50);
  text(s.t('cardCaption'), 110, 54, AppColors.accentMist);
  text(
    s.count('year', report.gregorian.years),
    200,
    150,
    white,
    weight: FontWeight.w800,
  );
  text(
    s.ageText(0, report.gregorian.months, report.gregorian.days),
    400,
    58,
    white,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(120, 540, 840, 230),
      const Radius.circular(40),
    ),
    Paint()..color = const Color(0x33FFFFFF),
  );
  text(s.t('hijriAge'), 570, 46, AppColors.accentMist);
  text(
    s.ageText(report.hijri.years, report.hijri.months, report.hijri.days),
    640,
    56,
    gold,
    weight: FontWeight.w800,
  );
  text(s.t('appName'), 900, 48, white);

  final image = await recorder.endRecording().toImage(1080, 1080);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

Future<void> shareAgeCard(
  Strings s,
  AgeReport report,
  String message, {
  Rect? origin,
}) async {
  final bytes = await renderAgeCard(s, report);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: 'image/png', name: 'age.png')],
      fileNameOverrides: const ['age.png'],
      text: message,
      sharePositionOrigin: origin,
    ),
  );
}
