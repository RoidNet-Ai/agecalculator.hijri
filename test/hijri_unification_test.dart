import 'package:flutter_test/flutter_test.dart';
import 'package:age_calculator_hijri/core/calendar/age_calculator.dart';
import 'package:age_calculator_hijri/core/calendar/hijri_calendar_service.dart';
import 'package:age_calculator_hijri/core/calendar/ymd.dart';
import 'package:age_calculator_hijri/core/l10n/strings.dart';
import 'package:age_calculator_hijri/core/widgets/date_text.dart';

/// Regression: the Age tab and the Convert tab once showed different Hijri
/// dates for the same Gregorian day (25 vs 26 Jumada al-Thani 1448 for
/// 6 Dec 2026). Both must go through the single shared conversion
/// (HijriCal, Umm al-Qura). Anchors verified against ummulqura.org.sa
/// annual tables (1448) and two independent converters (December 2026).
void main() {
  test('Umm al-Qura anchors', () {
    // Official ummulqura.org.sa 1448 table.
    expect(HijriCal.toGregorian(Ymd(1448, 1, 1)), DateTime.utc(2026, 6, 16));
    expect(HijriCal.toGregorian(Ymd(1448, 2, 1)), DateTime.utc(2026, 7, 15));
    // 1 Ramadan 1447.
    expect(HijriCal.toGregorian(Ymd(1447, 9, 1)), DateTime.utc(2026, 2, 18));
    // Round trips through the shared function.
    final h = HijriCal.fromGregorian(DateTime(2026, 12, 6));
    expect((h.y, h.m, h.d), (1448, 6, 26));
    expect(HijriCal.toGregorian(h), DateTime.utc(2026, 12, 6));
  });

  test('Age tab and Convert tab return the same Hijri date', () {
    final s = Strings('en');
    for (final g in [
      DateTime(2026, 12, 6),
      DateTime(2026, 12, 7),
      DateTime(2027, 1, 1),
      DateTime(2026, 6, 16),
      DateTime(2026, 2, 18),
      DateTime(2030, 5, 20),
      DateTime(2024, 3, 11),
    ]) {
      for (final adjust in [0, 1, -1]) {
        // Convert tab path: dateIn(..., hijri: true).
        final convertTab = dateIn(s, g, hijri: true, adjust: adjust);
        // Age tab path (_TodayHeader): HijriCal.fromGregorian with same
        // adjust, formatted the same way.
        final h = HijriCal.fromGregorian(g, adjust: adjust);
        final ageTab = s.hijriDate(h.y, h.m, h.d);
        expect(ageTab, convertTab, reason: '$g adjust=$adjust');
        // Age calculation converts the target through the same function.
        final rep = AgeReport.compute(DateTime(1991, 4, 1), g, hijriAdjust: adjust);
        expect(rep, isNotNull);
        final tH = HijriCal.fromGregorian(g, adjust: adjust);
        expect(rep!.nextHijri, isNotNull, reason: 'target $tH');
      }
    }
  });
}
