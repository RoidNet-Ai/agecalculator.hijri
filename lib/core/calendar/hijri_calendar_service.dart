import 'package:hijri/hijri_calendar.dart';

import 'ymd.dart';

/// Hijri conversion.
///
/// Inside the Umm al-Qura table range (1356-1500 AH) the official Saudi
/// calendar is used. Outside it a tabular civil calendar is used, which is
/// within about a day of the observed calendar.
///
/// [adjust] shifts the Hijri date by whole days (moon-sighting differences
/// between countries): a positive value makes the Hijri date later.
class HijriCal {
  const HijriCal._();

  /// Official Umm al-Qura year tables that override the bundled package
  /// data. The package swaps the lengths of Jumada al-Awwal and Jumada
  /// al-Thani for 1427 and 1446, shifting every date in those two months
  /// by one day. Verified against the published Umm al-Qura month tables
  /// (December 2026). QA also flagged Shawwal 1485; left as-is because no
  /// official source contradicts the package there.
  static final Map<int, _YearTable> _yearOverrides = {
    // Package table gives Sha'ban 1364 only 28 days. ICU islamic-umalqura
    // (and published Umm al-Qura tables): 1 Muharram 1364 = 1944-12-17,
    // Sha'ban 29 days, Ramadan starts 1945-08-09.
    1364: _YearTable(1364, DateTime.utc(1944, 12, 17), const [
      29, 30, 29, 30, 29, 29, 30, 29, 30, 29, 30, 30,
    ]),
    // Same package-table defects, corrected from ICU islamic-umalqura:
    // 1356 totalled 353, 1363 Dhul-Hijjah ran 31, 1401 totalled 353.
    1356: _YearTable(1356, DateTime.utc(1937, 3, 14), const [
      29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 30, 30,
    ]),
    1363: _YearTable(1363, DateTime.utc(1943, 12, 28), const [
      30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 30,
    ]),
    1401: _YearTable(1401, DateTime.utc(1980, 11, 9), const [
      30, 30, 29, 30, 29, 29, 30, 29, 29, 30, 29, 30,
    ]),
    1427: _YearTable(1427, DateTime.utc(2006, 1, 31), const [
      29, 29, 30, 29, 30, 29, 30, 30, 29, 30, 30, 29,
    ]),
    1446: _YearTable(1446, DateTime.utc(2024, 7, 7), const [
      29, 30, 30, 30, 29, 30, 30, 29, 29, 30, 29, 29,
    ]),
  };

  static final DateTime _minUmm = DateTime.utc(1937, 3, 14);
  static final DateTime _maxUmm = DateTime.utc(2077, 11, 16);
  static const int _jdnUnixEpoch = 2440588;

  static bool _inUmmRange(DateTime g) =>
      !g.isBefore(_minUmm) && !g.isAfter(_maxUmm);

  static bool _yearInUmmRange(int hy) => hy >= 1356 && hy <= 1500;

  static int _gToJdn(DateTime g) =>
      dateOnly(g).millisecondsSinceEpoch ~/ 86400000 + _jdnUnixEpoch;

  static DateTime _jdnToG(int jdn) => DateTime.fromMillisecondsSinceEpoch(
    (jdn - _jdnUnixEpoch) * 86400000,
    isUtc: true,
  );

  // ---- tabular civil calendar ----

  static int _tabHijriToJdn(int y, int m, int d) =>
      d +
      (59 * (m - 1) + 1) ~/ 2 +
      (y - 1) * 354 +
      (3 + 11 * y) ~/ 30 +
      1948439;

  static Ymd _tabFromJdn(int jdn) {
    final y = (30 * (jdn - 1948440) + 10646) ~/ 10631;
    var m = ((jdn - (29 + _tabHijriToJdn(y, 1, 1))) / 29.5).ceil() + 1;
    if (m > 12) m = 12;
    if (m < 1) m = 1;
    final d = jdn - _tabHijriToJdn(y, m, 1) + 1;
    return Ymd(y, m, d);
  }

  static int _tabMonthLength(int y, int m) {
    if (m == 12) return (14 + 11 * y) % 30 < 11 ? 30 : 29;
    return m.isOdd ? 30 : 29;
  }

  // ---- public API ----

  static Ymd _base(DateTime g) {
    final day = dateOnly(g);
    if (_inUmmRange(day)) {
      // Override tables win, including their boundaries: the package
      // can start an overridden year a day early/late, so a date just
      // before a table start is the end of the previous year and a
      // date just after a table end is the start of the next year.
      for (final table in _yearOverrides.values) {
        final offset = day.difference(table.start).inDays;
        if (offset >= 0 && offset < table.totalDays) {
          return table.fromOffset(offset);
        }
        if (offset >= -2 && offset < 0) {
          final prevLen = monthLength(table.year - 1, 12);
          return Ymd(table.year - 1, 12, prevLen + offset + 1);
        }
        if (offset >= table.totalDays && offset < table.totalDays + 2) {
          return Ymd(table.year + 1, 1, offset - table.totalDays + 1);
        }
      }
      final h = HijriCalendar.fromDate(day);
      return Ymd(h.hYear, h.hMonth, h.hDay);
    }
    return _tabFromJdn(_gToJdn(day));
  }

  static DateTime _baseToGregorian(Ymd h) {
    final override = _yearOverrides[h.y];
    if (override != null) {
      final d = h.d.clamp(1, override.lengths[h.m - 1]);
      return override.start.add(Duration(days: override.offsetOf(h.m, d)));
    }
    if (_yearInUmmRange(h.y)) {
      final g = HijriCalendar().hijriToGregorian(h.y, h.m, h.d);
      return DateTime.utc(g.year, g.month, g.day);
    }
    return _jdnToG(_tabHijriToJdn(h.y, h.m, h.d));
  }

  static Ymd fromGregorian(DateTime g, {int adjust = 0}) =>
      _base(dateOnly(g).add(Duration(days: adjust)));

  static DateTime toGregorian(Ymd h, {int adjust = 0}) =>
      _baseToGregorian(h).subtract(Duration(days: adjust));

  static int monthLength(int y, int m) {
    final override = _yearOverrides[y];
    if (override != null) return override.lengths[m - 1];
    if (_yearInUmmRange(y)) {
      // Derive from the conversion itself: the package's getDaysInMonth
      // returns 28 for 1364/8 (and cannot be trusted), while its
      // hijriToGregorian table is the same source fromGregorian uses,
      // so the difference is always the true 29/30.
      final first = _baseToGregorian(Ymd(y, m, 1));
      final next = m == 12
          ? _baseToGregorian(Ymd(y + 1, 1, 1))
          : _baseToGregorian(Ymd(y, m + 1, 1));
      return next.difference(first).inDays;
    }
    return _tabMonthLength(y, m);
  }

  /// Hijri year bounds offered by the pickers.
  static const int minYear = 1300;
  static const int maxYear = 1500;
}


/// One official Umm al-Qura year: the Gregorian date of 1 Muharram and
/// the twelve official month lengths.
class _YearTable {
  const _YearTable(this.year, this.start, this.lengths);
  final int year;
  final DateTime start;
  final List<int> lengths;

  int get totalDays => lengths.fold(0, (a, b) => a + b);

  /// Days from 1 Muharram to [month]/[day].
  int offsetOf(int month, int day) {
    var offset = day - 1;
    for (var m = 1; m < month; m++) {
      offset += lengths[m - 1];
    }
    return offset;
  }

  Ymd fromOffset(int offset) {
    var month = 1;
    while (offset >= lengths[month - 1]) {
      offset -= lengths[month - 1];
      month++;
    }
    return Ymd(year, month, offset + 1);
  }
}
