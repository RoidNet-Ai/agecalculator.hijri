import 'package:age_calculator_hijri/core/l10n/strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  localizationTests();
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
    for (final key in [
      'appName',
      'dateOfBirth',
      'nextBirthdays',
      'privacyNote',
    ]) {
      expect(ar.t(key), isNot(key));
      expect(en.t(key), isNot(key));
    }
  });
}

void localizationTests() {
  const codes = ['en', 'ar', 'tr', 'ur', 'id', 'fr'];

  test(
    'every language defines every English key with the same placeholders',
    () {
      final en = Strings('en');
      final keys = Strings.keysFor('en').where(
        (k) => k != 'langEn' && k != 'langAr',
      ); // picker uses native names
      final ph = RegExp(r'\{[a-zA-Z]+\}');
      for (final c in codes) {
        final s = Strings(c);
        for (final k in keys) {
          final v = s.t(k);
          expect(Strings.hasKey(c, k), isTrue, reason: '$c missing $k');
          final a = ph.allMatches(en.t(k)).map((m) => m.group(0)).toSet();
          final b = ph.allMatches(v).map((m) => m.group(0)).toSet();
          expect(b, a, reason: '$c placeholders differ for $k');
        }
      }
    },
  );

  test('plural forms and separators per language', () {
    expect(Strings('fr').count('day', 0), '0 jour');
    expect(Strings('fr').count('day', 2), '2 jours');
    expect(Strings('tr').count('year', 5), '5 yıl');
    expect(Strings('id').count('day', 1234), '1.234 hari');
    expect(Strings('ur').count('month', 1), '1 مہینہ');
    expect(Strings('ur').count('month', 3), '3 مہینے');
    expect(Strings('ur').isRtl, isTrue);
    expect(Strings('tr').isRtl, isFalse);
  });

  test('month, weekday and zodiac tables are complete', () {
    for (final c in codes) {
      final s = Strings(c);
      for (var m = 1; m <= 12; m++) {
        expect(s.gregorianMonth(m), isNotEmpty);
        expect(s.hijriMonth(m), isNotEmpty);
      }
      for (var d = 1; d <= 7; d++) {
        expect(s.weekday(d), isNotEmpty);
      }
      for (var z = 0; z < 12; z++) {
        expect(s.zodiac(z), isNotEmpty);
      }
    }
  });
}
