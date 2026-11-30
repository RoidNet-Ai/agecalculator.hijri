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

  static final DateTime _minUmm = DateTime.utc(1937, 3, 14);
  static final DateTime _maxUmm = DateTime.utc(2077, 11, 16);
  static const int _jdnUnixEpoch = 2440588;

  static bool _inUmmRange(DateTime g) =>
      !g.isBefore(_minUmm) && !g.isAfter(_maxUmm);

  static bool _yearInUmmRange(int hy) => hy >= 1357 && hy <= 1499;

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
      final h = HijriCalendar.fromDate(day);
      return Ymd(h.hYear, h.hMonth, h.hDay);
    }
    return _tabFromJdn(_gToJdn(day));
  }

  static DateTime _baseToGregorian(Ymd h) {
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
    if (_yearInUmmRange(y)) return HijriCalendar.now().getDaysInMonth(y, m);
    return _tabMonthLength(y, m);
  }

  /// Hijri year bounds offered by the pickers.
  static const int minYear = 1300;
  static const int maxYear = 1500;
}
