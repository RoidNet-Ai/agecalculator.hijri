import 'hijri_calendar_service.dart';
import 'ymd.dart';

/// Fixed-date Islamic occasions, as Hijri month and day.
enum IslamicEvent {
  newYear(1, 1),
  ashura(1, 10),
  ramadan(9, 1),
  eidFitr(10, 1),
  arafah(12, 9),
  eidAdha(12, 10);

  const IslamicEvent(this.month, this.day);
  final int month;
  final int day;
}

class UpcomingEvent {
  const UpcomingEvent(this.event, this.date, this.daysUntil, this.hijriYear);
  final IslamicEvent event;

  /// Gregorian date of the occasion (today counts).
  final DateTime date;
  final int daysUntil;
  final int hijriYear;
}

/// Next occurrence of every occasion, soonest first.
List<UpcomingEvent> upcomingEvents(DateTime today, {int adjust = 0}) {
  final day = dateOnly(today);
  final hy = HijriCal.fromGregorian(day, adjust: adjust).y;
  final out = <UpcomingEvent>[];
  for (final e in IslamicEvent.values) {
    for (final year in [hy, hy + 1]) {
      final g = HijriCal.toGregorian(Ymd(year, e.month, e.day), adjust: adjust);
      if (!g.isBefore(day)) {
        out.add(UpcomingEvent(e, g, daysBetween(day, g), year));
        break;
      }
    }
  }
  out.sort((a, b) => a.daysUntil.compareTo(b.daysUntil));
  return out;
}
