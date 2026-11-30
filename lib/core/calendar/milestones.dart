enum MilestoneUnit { days, weeks, hours, seconds }

/// A round number of days, weeks, hours or seconds lived.
class Milestone {
  const Milestone(this.unit, this.amount, this.date);
  final MilestoneUnit unit;
  final int amount;

  /// Gregorian date (UTC midnight) on which the milestone is reached.
  final DateTime date;
}

const _targets = <MilestoneUnit, List<int>>{
  MilestoneUnit.days: [1000, 5000, 10000, 15000, 20000, 25000, 30000],
  MilestoneUnit.weeks: [1000, 2000, 3000, 4000],
  MilestoneUnit.hours: [100000, 200000, 300000, 500000],
  MilestoneUnit.seconds: [
    100000000,
    500000000,
    1000000000,
    1500000000,
    2000000000,
    3000000000,
  ],
};

/// All milestones for [birth], sorted by date. Day N follows the app's
/// "10,000th day" rule: the birth date is day 1.
List<Milestone> milestonesFor(DateTime birth) {
  final b = DateTime.utc(birth.year, birth.month, birth.day);
  final out = <Milestone>[];
  _targets.forEach((unit, list) {
    for (final n in list) {
      final DateTime date = switch (unit) {
        MilestoneUnit.days => b.add(Duration(days: n - 1)),
        MilestoneUnit.weeks => b.add(Duration(days: n * 7 - 1)),
        MilestoneUnit.hours => b.add(Duration(hours: n)),
        MilestoneUnit.seconds => b.add(Duration(seconds: n)),
      };
      out.add(
        Milestone(unit, n, DateTime.utc(date.year, date.month, date.day)),
      );
    }
  });
  out.sort((a, c) => a.date.compareTo(c.date));
  // Drop milestones further than 100 years out (not useful to show).
  return out.where((m) => m.date.year <= b.year + 100).toList();
}

/// The [past] most recent and [upcoming] next milestones around [today].
({List<Milestone> past, List<Milestone> upcoming}) milestonesAround(
  DateTime birth,
  DateTime today, {
  int past = 2,
  int upcoming = 4,
}) {
  final all = milestonesFor(birth);
  final t = DateTime.utc(today.year, today.month, today.day);
  final done = all.where((m) => m.date.isBefore(t)).toList();
  final next = all.where((m) => !m.date.isBefore(t)).toList();
  return (
    past: done.length > past ? done.sublist(done.length - past) : done,
    upcoming: next.take(upcoming).toList(),
  );
}
