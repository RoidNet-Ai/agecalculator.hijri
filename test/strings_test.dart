import 'package:age_calculator_hijri/core/l10n/strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ar = Strings('ar');
  final en = Strings('en');

  test('Arabic plural forms', () {
    expect(ar.count('year', 1), 'سنة واحدة');
    expect(ar.count('year', 2), 'سنتان');
    expect(ar.count('year', 5), '5 سنوات');
    expect(ar.count('year', 11), '11 سنة');
    expect(ar.count('day', 25), '25 يوماً');
    expect(ar.count('month', 10), '10 أشهر');
    expect(ar.count('day', 102), '102 يوماً');
    expect(ar.count('day', 111), '111 يوماً');
  });

  test('English plurals and grouping', () {
    expect(en.count('day', 1), '1 day');
    expect(en.count('day', 0), '0 days');
    expect(en.count('year', 35), '35 years');
    expect(en.group(1234567), '1,234,567');
  });

  test('age text skips zero parts', () {
    expect(en.ageText(35, 0, 4), '35 years, 4 days');
    expect(en.ageText(0, 0, 0), '0 days');
    expect(ar.ageText(2, 1, 0), 'سنتان، شهر واحد');
  });

  test('both languages define the same keys', () {
    // Spot-check that every key used by the UI exists in Arabic.
    for (final key in ['appName', 'dateOfBirth', 'nextBirthdays', 'privacyNote']) {
      expect(ar.t(key), isNot(key));
      expect(en.t(key), isNot(key));
    }
  });
}
