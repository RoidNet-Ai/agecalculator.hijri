import 'package:age_calculator_hijri/core/calendar/age_calculator.dart';
import 'package:age_calculator_hijri/core/calendar/islamic_events.dart';
import 'package:age_calculator_hijri/core/calendar/ymd.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('upcoming events are sorted, never in the past, one per occasion', () {
    final today = DateTime.utc(2026, 11, 27);
    final list = upcomingEvents(today);
    expect(list.length, IslamicEvent.values.length);
    for (var i = 0; i < list.length; i++) {
      expect(list[i].daysUntil, greaterThanOrEqualTo(0));
      expect(list[i].date.isBefore(today), isFalse);
      if (i > 0) {
        expect(list[i].daysUntil, greaterThanOrEqualTo(list[i - 1].daysUntil));
      }
    }
  });

  test(
    'Ramadan 1448 begins in early 2027 and Eid follows about 30 days later',
    () {
      final list = upcomingEvents(DateTime.utc(2026, 11, 27));
      final ramadan = list.firstWhere((e) => e.event == IslamicEvent.ramadan);
      final eid = list.firstWhere((e) => e.event == IslamicEvent.eidFitr);
      expect(ramadan.date.year, 2027);
      expect(ramadan.date.month, 2);
      final gap = daysBetween(ramadan.date, eid.date);
      expect(gap == 29 || gap == 30, isTrue);
    },
  );

  test('an event today counts as zero days', () {
    final first = upcomingEvents(DateTime.utc(2026, 11, 27)).first;
    final again = upcomingEvents(first.date);
    expect(again.first.daysUntil, 0);
  });

  test('date difference is calendar aware', () {
    final p = diffParts(
      const Ymd(2000, 1, 31),
      const Ymd(2000, 3, 1),
      gregorianMonthLength,
    );
    expect(p.years, 0);
    expect(p.months, 0);
    expect(p.days, 30);
  });
}
