import 'package:age_calculator_hijri/core/state/app_store.dart';

/// Demo data for store screenshots and widget tests.
AppState seedState({required bool arabic}) {
  final names = arabic
      ? ['سارة', 'عمر', 'ليلى', 'يوسف', 'نور', 'مريم', 'حسن', 'آدم']
      : ['Sara', 'Omar', 'Layla', 'Yusuf', 'Noor', 'Mariam', 'Hassan', 'Adam'];
  final births = [
    DateTime.utc(1994, 12, 3),
    DateTime.utc(1988, 2, 19),
    DateTime.utc(2015, 12, 21),
    DateTime.utc(1961, 8, 8),
    DateTime.utc(2001, 11, 30),
    DateTime.utc(1999, 3, 11),
    DateTime.utc(1975, 5, 27),
    DateTime.utc(2019, 9, 2),
  ];
  return AppState(
    people: [
      for (var i = 0; i < names.length; i++)
        Person(id: 'p$i', name: names[i], birth: births[i], hijriInput: i == 3),
    ],
    localeCode: arabic ? 'ar' : 'en',
    lastBirth: DateTime.utc(1993, 6, 14),
  );
}
