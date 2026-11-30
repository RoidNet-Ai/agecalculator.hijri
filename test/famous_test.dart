import 'dart:io';

import 'package:age_calculator_hijri/core/famous/famous_birthdays.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bundled data covers every day incl. Feb 29 and parses', () {
    final m = parseFamous(
      File('assets/famous_birthdays.json').readAsStringSync(),
    );
    expect(m.length, 366);
    for (final e in m.entries) {
      expect(e.value.length, greaterThanOrEqualTo(5), reason: e.key);
      for (final f in e.value) {
        expect(f.names.length, 6);
        expect(f.names[0].trim(), isNotEmpty);
        expect(f.year, inInclusiveRange(1, 2025));
      }
    }
    expect(m['02-29']!.first.name('ar'), isNotEmpty);
  });
}
