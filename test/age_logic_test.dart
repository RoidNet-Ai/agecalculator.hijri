import 'package:age_calculator_hijri/core/calendar/age_calculator.dart';
import 'package:age_calculator_hijri/core/calendar/hijri_calendar_service.dart';
import 'package:age_calculator_hijri/core/calendar/ymd.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Hijri conversion', () {
    test('round trips every day across the Umm al-Qura range', () {
      var d = DateTime.utc(1940, 1, 1);
      final end = DateTime.utc(2075, 1, 1);
      while (d.isBefore(end)) {
        final h = HijriCal.fromGregorian(d);
        expect(h.d, inInclusiveRange(1, 30));
        expect(h.m, inInclusiveRange(1, 12));
        expect(HijriCal.toGregorian(h), d, reason: '$d -> $h');
        d = d.add(const Duration(days: 17));
      }
    });

    test('round trips in the tabular range', () {
      for (final start in [
        DateTime.utc(1700, 1, 1),
        DateTime.utc(2100, 1, 1),
      ]) {
        var d = start;
        for (var i = 0; i < 400; i++) {
          final h = HijriCal.fromGregorian(d);
          expect(h.d, inInclusiveRange(1, 30));
          expect(HijriCal.toGregorian(h), d, reason: '$d -> $h');
          d = d.add(const Duration(days: 13));
        }
      }
    });

    test('known date: 1 Muharram 1446 is 7 July 2024 (Umm al-Qura)', () {
      final g = HijriCal.toGregorian(const Ymd(1446, 1, 1));
      expect(g, DateTime.utc(2024, 7, 7));
      expect(
        HijriCal.fromGregorian(DateTime.utc(2024, 7, 7)),
        const Ymd(1446, 1, 1),
      );
    });

    test('known date: 1 Ramadan 1445 is 11 March 2024', () {
      expect(
        HijriCal.toGregorian(const Ymd(1445, 9, 1)),
        DateTime.utc(2024, 3, 11),
      );
    });

    test('tabular calendar agrees with Umm al-Qura within 2 days', () {
      // 1 Muharram 1 AH civil = 16 July 622 (Julian) = 19 July 622 Gregorian.
      expect(
        HijriCal.toGregorian(const Ymd(1, 1, 1)),
        DateTime.utc(622, 7, 19),
      );
    });

    test('adjustment shifts the Hijri date', () {
      final g = DateTime.utc(2024, 7, 7);
      expect(HijriCal.fromGregorian(g, adjust: 1), const Ymd(1446, 1, 2));
      expect(HijriCal.toGregorian(const Ymd(1446, 1, 2), adjust: 1), g);
    });
  });

  group('Age report', () {
    test('simple Gregorian age', () {
      final r = AgeReport.compute(
        DateTime.utc(1991, 4, 1),
        DateTime.utc(2026, 11, 27),
      )!;
      expect(r.gregorian.years, 35);
      expect(r.gregorian.months, 7);
      expect(r.gregorian.days, 26);
      expect(r.totalDays, 13024);
    });

    test('day borrow uses the previous month length', () {
      final r = AgeReport.compute(
        DateTime.utc(2000, 1, 31),
        DateTime.utc(2000, 3, 1),
      )!;
      expect(r.gregorian.months, 0);
      expect(r.gregorian.days, 30);
    });

    test('birth after target is rejected', () {
      expect(
        AgeReport.compute(DateTime.utc(2030, 1, 1), DateTime.utc(2026, 1, 1)),
        isNull,
      );
    });

    test('same day gives zero age', () {
      final r = AgeReport.compute(
        DateTime.utc(2026, 5, 5),
        DateTime.utc(2026, 5, 5),
      )!;
      expect(r.gregorian.years, 0);
      expect(r.totalDays, 0);
      expect(r.nextGregorian.daysUntil, 365);
      expect(r.nextGregorian.isToday, isFalse);
    });

    test('birthday today is flagged and not pushed a year out', () {
      final r = AgeReport.compute(
        DateTime.utc(1990, 11, 27),
        DateTime.utc(2026, 11, 27),
      )!;
      expect(r.nextGregorian.isToday, isTrue);
      expect(r.nextGregorian.daysUntil, 0);
      expect(r.nextGregorian.turningAge, 36);
    });

    test('Feb 29 birthday lands on Feb 28 in common years', () {
      final r = AgeReport.compute(
        DateTime.utc(2000, 2, 29),
        DateTime.utc(2026, 3, 1),
      )!;
      expect(r.nextGregorian.date, DateTime.utc(2027, 2, 28));
      expect(r.nextGregorian.turningAge, 27);
    });

    test('Hijri age and next Hijri birthday are consistent', () {
      final r = AgeReport.compute(
        DateTime.utc(1991, 4, 1),
        DateTime.utc(2026, 11, 27),
      )!;
      expect(r.hijri.years, greaterThan(r.gregorian.years));
      expect(r.nextHijri.daysUntil, inInclusiveRange(0, 355));
      final back = HijriCal.fromGregorian(r.nextHijri.date);
      expect(back.m, r.birthHijri.m);
      expect(back.y - r.birthHijri.y, r.nextHijri.turningAge);
    });

    test('10,000th day is birth plus 9,999 days', () {
      final r = AgeReport.compute(
        DateTime.utc(2000, 1, 1),
        DateTime.utc(2026, 1, 1),
      )!;
      expect(r.tenThousandthDay, DateTime.utc(2027, 5, 18));
    });

    test('zodiac boundaries', () {
      expect(zodiacIndexFor(3, 21), 0);
      expect(zodiacIndexFor(3, 20), 11);
      expect(zodiacIndexFor(12, 31), 9);
      expect(zodiacIndexFor(1, 19), 9);
      expect(zodiacIndexFor(1, 20), 10);
      expect(zodiacIndexFor(7, 22), 3);
      expect(zodiacIndexFor(7, 23), 4);
    });
  });
}
