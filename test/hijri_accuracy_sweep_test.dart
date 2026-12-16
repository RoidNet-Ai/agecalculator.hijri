import 'package:age_calculator_hijri/core/calendar/hijri_calendar_service.dart';
import 'package:age_calculator_hijri/core/calendar/ymd.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hijri accuracy: round-trip every month across the whole Umm al-Qura
/// table range and the tabular range outside it, month lengths sane,
/// and the moon-sighting adjustment shifts by exactly whole days.
void main() {
  test('round-trip sweep 1937-2077 (Umm al-Qura range)', () {
    var day = DateTime.utc(1937, 3, 14);
    final end = DateTime.utc(2077, 11, 16);
    var checked = 0;
    while (!day.isAfter(end)) {
      final h = HijriCal.fromGregorian(day);
      expect(HijriCal.toGregorian(h), day, reason: '$day -> $h');
      expect(h.m, inInclusiveRange(1, 12));
      expect(h.d, inInclusiveRange(1, HijriCal.monthLength(h.y, h.m)));
      day = day.add(const Duration(days: 37));
      checked++;
    }
    expect(checked, greaterThan(1300));
  });

  test('round-trip outside the table (tabular calendar)', () {
    for (final g in [
      DateTime.utc(1900, 1, 1),
      DateTime.utc(1880, 6, 15),
      DateTime.utc(2100, 12, 31),
    ]) {
      final h = HijriCal.fromGregorian(g);
      expect(HijriCal.toGregorian(h), g, reason: '$g -> $h');
    }
  });

  test('every Hijri month length is 29 or 30, years 354 or 355', () {
    for (var y = 1357; y <= 1499; y++) {
      var total = 0;
      for (var m = 1; m <= 12; m++) {
        final len = HijriCal.monthLength(y, m);
        expect(len, anyOf(29, 30), reason: '$y/$m');
        total += len;
      }
      expect(total, anyOf(354, 355), reason: '$y');
    }
  });

  test('adjust shifts by whole days and back', () {
    final g = DateTime.utc(2026, 12, 17);
    final base = HijriCal.fromGregorian(g);
    expect(HijriCal.fromGregorian(g, adjust: 1),
        HijriCal.fromGregorian(g.add(const Duration(days: 1))));
    expect(HijriCal.toGregorian(base, adjust: 1),
        g.subtract(const Duration(days: 1)));
    expect(HijriCal.toGregorian(base, adjust: -1),
        g.add(const Duration(days: 1)));
  });

  test('known official dates stay pinned', () {
    // 1 Muharram 1448 and 1 Ramadan 1447 (official Umm al-Qura tables).
    expect(HijriCal.toGregorian(const Ymd(1448, 1, 1)),
        DateTime.utc(2026, 6, 16));
    expect(HijriCal.toGregorian(const Ymd(1447, 9, 1)),
        DateTime.utc(2026, 2, 18));
    expect(HijriCal.fromGregorian(DateTime.utc(2026, 12, 6)),
        const Ymd(1448, 6, 26));
  });
}
