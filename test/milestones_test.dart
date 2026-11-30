import 'package:age_calculator_hijri/core/calendar/milestones.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final birth = DateTime.utc(1993, 6, 14);

  test('10,000th day matches the 9,999 days after birth rule', () {
    final m = milestonesFor(birth)
        .firstWhere((m) => m.unit == MilestoneUnit.days && m.amount == 10000);
    expect(m.date, birth.add(const Duration(days: 9999)));
  });

  test('1 billion seconds is 11,574 days after birth', () {
    final m = milestonesFor(birth).firstWhere(
      (m) => m.unit == MilestoneUnit.seconds && m.amount == 1000000000,
    );
    expect(m.date, birth.add(const Duration(days: 11574)));
  });

  test('around today splits past and upcoming', () {
    final r = milestonesAround(birth, DateTime.utc(2026, 11, 27));
    expect(r.upcoming.isNotEmpty, isTrue);
    expect(r.upcoming.first.date.isBefore(DateTime.utc(2026, 11, 27)), isFalse);
    for (final p in r.past) {
      expect(p.date.isBefore(DateTime.utc(2026, 11, 27)), isTrue);
    }
  });
}
