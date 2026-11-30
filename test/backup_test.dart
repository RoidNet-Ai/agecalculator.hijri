import 'package:age_calculator_hijri/core/backup/backup.dart';
import 'package:age_calculator_hijri/core/state/app_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final state = AppState(
    people: [
      Person(id: 'a', name: 'Sara', birth: DateTime.utc(1994, 12, 3)),
      Person(
        id: 'b',
        name: 'عمر',
        birth: DateTime.utc(1988, 2, 29),
        hijriInput: true,
      ),
    ],
  );

  test('round trip keeps people', () {
    final back = parseBackup(exportBackup(state));
    expect(back.length, 2);
    expect(back[1].name, 'عمر');
    expect(back[1].birth, DateTime.utc(1988, 2, 29));
    expect(back[1].hijriInput, isTrue);
  });

  test('rejects text that is not a backup', () {
    expect(() => parseBackup('hello'), throwsFormatException);
    expect(() => parseBackup('{"people": []}'), throwsFormatException);
  });

  test('skips broken entries but keeps the rest', () {
    final raw =
        '{"app":"age_calculator_hijri","schema":1,"people":[{"id":"x"},{"id":"y","name":"Ali","birth":"2000-01-01","hijriInput":false}]}';
    final r = parseBackup(raw);
    expect(r.length, 1);
    expect(r.single.name, 'Ali');
  });
}
