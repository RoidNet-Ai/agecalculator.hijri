import 'package:age_calculator_hijri/core/calendar/hijri_calendar_service.dart';
import 'package:age_calculator_hijri/core/calendar/ymd.dart';
import 'package:flutter_test/flutter_test.dart';

/// The bundled hijri package swaps the Jumada al-Awwal / Jumada al-Thani
/// lengths for 1427 and 1446. These pin the official Umm al-Qura values.
/// Source: published Umm al-Qura month tables (see hijri_calendar_service).
void main() {
  test('official month lengths for the overridden years', () {
    expect(HijriCal.monthLength(1446, 5), 29);
    expect(HijriCal.monthLength(1446, 6), 30);
    expect(HijriCal.monthLength(1427, 5), 30);
    expect(HijriCal.monthLength(1427, 6), 29);
    // Unaffected neighbours keep working.
    expect(HijriCal.monthLength(1447, 9), 30);
  });

  test('1446 Jumada al-Thani converts to the official dates', () {
    expect(HijriCal.toGregorian(const Ymd(1446, 6, 1)), DateTime.utc(2024, 12, 2));
    expect(HijriCal.fromGregorian(DateTime.utc(2024, 12, 2)), const Ymd(1446, 6, 1));
    expect(HijriCal.fromGregorian(DateTime.utc(2024, 12, 1)), const Ymd(1446, 5, 29));
    expect(HijriCal.fromGregorian(DateTime.utc(2024, 11, 3)), const Ymd(1446, 5, 1));
    expect(HijriCal.fromGregorian(DateTime.utc(2024, 12, 31)), const Ymd(1446, 6, 30));
    // Year boundaries are untouched.
    expect(HijriCal.fromGregorian(DateTime.utc(2024, 7, 7)), const Ymd(1446, 1, 1));
    expect(HijriCal.fromGregorian(DateTime.utc(2025, 6, 25)), const Ymd(1446, 12, 29));
  });

  test('1427 Jumada al-Thani converts to the official dates', () {
    expect(HijriCal.toGregorian(const Ymd(1427, 6, 1)), DateTime.utc(2006, 6, 27));
    expect(HijriCal.fromGregorian(DateTime.utc(2006, 6, 27)), const Ymd(1427, 6, 1));
    expect(HijriCal.fromGregorian(DateTime.utc(2006, 6, 26)), const Ymd(1427, 5, 30));
    expect(HijriCal.toGregorian(const Ymd(1427, 6, 29)), DateTime.utc(2006, 7, 25));
    expect(HijriCal.fromGregorian(DateTime.utc(2006, 7, 26)), const Ymd(1427, 7, 1));
  });

  test('round-trips inside the overridden months', () {
    for (final ymd in [
      const Ymd(1446, 5, 15),
      const Ymd(1446, 6, 15),
      const Ymd(1427, 5, 1),
      const Ymd(1427, 6, 29),
    ]) {
      expect(HijriCal.fromGregorian(HijriCal.toGregorian(ymd)), ymd);
    }
  });
}
