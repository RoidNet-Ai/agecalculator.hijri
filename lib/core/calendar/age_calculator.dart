import 'hijri_calendar_service.dart';
import 'ymd.dart';

class AgeParts {
  const AgeParts(this.years, this.months, this.days);
  final int years;
  final int months;
  final int days;
}

int gregorianMonthLength(int y, int m) => DateTime.utc(y, m + 1, 0).day;

/// Calendar-aware difference between two dates of the same calendar.
AgeParts diffParts(Ymd from, Ymd to, int Function(int y, int m) monthLen) {
  var years = to.y - from.y;
  var months = to.m - from.m;
  var days = to.d - from.d;
  // Borrow whole months until the day count is valid. A second borrow is
  // needed when the previous month is shorter than the birth day (31 Jan).
  var borrowYear = to.y;
  var borrowMonth = to.m;
  while (days < 0) {
    months -= 1;
    borrowMonth -= 1;
    if (borrowMonth == 0) {
      borrowMonth = 12;
      borrowYear -= 1;
    }
    days += monthLen(borrowYear, borrowMonth);
  }
  if (months < 0) {
    years -= 1;
    months += 12;
  }
  return AgeParts(years, months, days);
}

class NextBirthday {
  const NextBirthday({
    required this.date,
    required this.daysUntil,
    required this.turningAge,
    required this.isToday,
  });

  /// Gregorian date of the next birthday (today counts).
  final DateTime date;
  final int daysUntil;
  final int turningAge;
  final bool isToday;
}

/// Everything the result screen shows, computed from a birth date and a
/// target date. Pure Dart, no Flutter imports, fully testable.
class AgeReport {
  AgeReport._({
    required this.birth,
    required this.target,
    required this.birthHijri,
    required this.targetHijri,
    required this.gregorian,
    required this.hijri,
    required this.totalDays,
    required this.nextGregorian,
    required this.nextHijri,
    required this.zodiacIndex,
    required this.tenThousandthDay,
  });

  final DateTime birth;
  final DateTime target;
  final Ymd birthHijri;
  final Ymd targetHijri;
  final AgeParts gregorian;
  final AgeParts hijri;
  final int totalDays;
  final NextBirthday nextGregorian;
  final NextBirthday nextHijri;

  /// 0 = Aries ... 11 = Pisces.
  final int zodiacIndex;
  final DateTime tenThousandthDay;

  int get totalWeeks => totalDays ~/ 7;
  int get weeksRemainderDays => totalDays % 7;
  int get totalMonthsGregorian => gregorian.years * 12 + gregorian.months;
  int get totalMonthsHijri => hijri.years * 12 + hijri.months;
  int get totalHours => totalDays * 24;
  int get totalMinutes => totalDays * 24 * 60;

  /// Days from the target date to the 10,000th day of life (negative if past).
  int get daysToTenThousand => daysBetween(target, tenThousandthDay);

  /// ISO weekday of the birth date (1 = Monday ... 7 = Sunday).
  int get birthWeekday => birth.weekday;

  /// Progress through the current Gregorian year of age, 0..1.
  double get yearProgress {
    final lastBirthday = _addYears(birth, gregorian.years);
    final span = daysBetween(lastBirthday, nextGregorian.date);
    if (span <= 0) return 1;
    final done = daysBetween(lastBirthday, target);
    return (done / span).clamp(0.0, 1.0);
  }

  static DateTime _addYears(DateTime d, int years) {
    final y = d.year + years;
    final day = (d.month == 2 && d.day == 29 && gregorianMonthLength(y, 2) < 29)
        ? 28
        : d.day;
    return DateTime.utc(y, d.month, day);
  }

  /// Returns null when [birth] is after [target].
  static AgeReport? compute(
    DateTime birthDate,
    DateTime targetDate, {
    int hijriAdjust = 0,
  }) {
    final b = dateOnly(birthDate);
    final t = dateOnly(targetDate);
    if (b.isAfter(t)) return null;

    final bH = HijriCal.fromGregorian(b, adjust: hijriAdjust);
    final tH = HijriCal.fromGregorian(t, adjust: hijriAdjust);
    final bG = Ymd(b.year, b.month, b.day);
    final tG = Ymd(t.year, t.month, t.day);

    return AgeReport._(
      birth: b,
      target: t,
      birthHijri: bH,
      targetHijri: tH,
      gregorian: diffParts(bG, tG, gregorianMonthLength),
      hijri: diffParts(bH, tH, HijriCal.monthLength),
      totalDays: daysBetween(b, t),
      nextGregorian: _nextGregorian(b, t),
      nextHijri: _nextHijri(bH, tH, t, hijriAdjust),
      zodiacIndex: zodiacIndexFor(b.month, b.day),
      tenThousandthDay: b.add(const Duration(days: 9999)),
    );
  }

  static NextBirthday _nextGregorian(DateTime b, DateTime t) {
    var year = t.year;
    DateTime candidate() =>
        _addYears(DateTime.utc(b.year, b.month, b.day), year - b.year);
    var next = candidate();
    if (next.isBefore(t) || (next == t && t == b)) {
      year += 1;
      next = candidate();
    }
    return NextBirthday(
      date: next,
      daysUntil: daysBetween(t, next),
      turningAge: year - b.year,
      isToday: next == t,
    );
  }

  static NextBirthday _nextHijri(Ymd bH, Ymd tH, DateTime t, int adjust) {
    var year = tH.y;
    Ymd candidate() =>
        Ymd(year, bH.m, bH.d.clamp(1, HijriCal.monthLength(year, bH.m)));
    var next = candidate();
    if (next.compareTo(tH) < 0 || (next == tH && tH == bH)) {
      year += 1;
      next = candidate();
    }
    final g = HijriCal.toGregorian(next, adjust: adjust);
    return NextBirthday(
      date: g,
      daysUntil: daysBetween(t, g),
      turningAge: year - bH.y,
      isToday: g == t,
    );
  }
}

/// Western zodiac sign index (0 = Aries ... 11 = Pisces) for a month/day.
int zodiacIndexFor(int month, int day) {
  // Chronological sign start dates: month, day, sign index.
  const starts = <List<int>>[
    [1, 20, 10], // Aquarius
    [2, 19, 11], // Pisces
    [3, 21, 0], // Aries
    [4, 20, 1], // Taurus
    [5, 21, 2], // Gemini
    [6, 21, 3], // Cancer
    [7, 23, 4], // Leo
    [8, 23, 5], // Virgo
    [9, 23, 6], // Libra
    [10, 23, 7], // Scorpio
    [11, 22, 8], // Sagittarius
    [12, 22, 9], // Capricorn
  ];
  var index = 9; // Capricorn also covers Jan 1 - Jan 19
  for (final s in starts) {
    if (month > s[0] || (month == s[0] && day >= s[1])) index = s[2];
  }
  return index;
}
