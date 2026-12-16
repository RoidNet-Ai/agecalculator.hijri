// ignore_for_file: avoid_print
import 'package:age_calculator_hijri/core/calendar/hijri_calendar_service.dart';
import 'package:age_calculator_hijri/core/calendar/age_calculator.dart';
import 'package:age_calculator_hijri/core/calendar/ymd.dart';

void main() {
  final today = DateTime(2026, 12, 6);
  final h = HijriCal.fromGregorian(today);
  print('fromGregorian(2026-12-06): ${h.y}-${h.m}-${h.d}');
  final rep = AgeReport.compute(DateTime(1991, 4, 1), today, hijriAdjust: 0);
  if (rep != null) {
    print('hijri age: ${rep.hijri.years}y ${rep.hijri.months}m ${rep.hijri.days}d');
  }
  print('monthLength(1448,5)=${HijriCal.monthLength(1448, 5)} monthLength(1448,6)=${HijriCal.monthLength(1448, 6)}');
  print('1448-6-25 -> ${HijriCal.toGregorian(Ymd(1448, 6, 25))}');
  print('1448-6-26 -> ${HijriCal.toGregorian(Ymd(1448, 6, 26))}');
  print('1 Muh 1448 -> ${HijriCal.toGregorian(Ymd(1448, 1, 1))}');
}
