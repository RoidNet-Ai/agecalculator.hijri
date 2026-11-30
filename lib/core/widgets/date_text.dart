import '../calendar/hijri_calendar_service.dart';
import '../l10n/strings.dart';

/// Formats a Gregorian date as text in the requested calendar.
String dateIn(Strings s, DateTime g, {required bool hijri, int adjust = 0}) {
  if (!hijri) return s.gregorianDate(g);
  final h = HijriCal.fromGregorian(g, adjust: adjust);
  return s.hijriDate(h.y, h.m, h.d);
}

/// Shows the date in the input calendar first, then in the other one.
(String, String) dateBothWays(
  Strings s,
  DateTime g, {
  required bool hijriFirst,
  int adjust = 0,
}) {
  return (
    dateIn(s, g, hijri: hijriFirst, adjust: adjust),
    dateIn(s, g, hijri: !hijriFirst, adjust: adjust),
  );
}
