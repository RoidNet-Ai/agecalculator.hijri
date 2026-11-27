/// A calendar date without time, usable for both Gregorian and Hijri.
class Ymd implements Comparable<Ymd> {
  const Ymd(this.y, this.m, this.d);

  final int y;
  final int m;
  final int d;

  @override
  int compareTo(Ymd other) {
    if (y != other.y) return y.compareTo(other.y);
    if (m != other.m) return m.compareTo(other.m);
    return d.compareTo(other.d);
  }

  @override
  bool operator ==(Object other) =>
      other is Ymd && other.y == y && other.m == m && other.d == d;

  @override
  int get hashCode => Object.hash(y, m, d);

  @override
  String toString() => '$y-$m-$d';
}

/// Normalises any DateTime to a UTC date at midnight, so day arithmetic is
/// immune to daylight-saving shifts.
DateTime dateOnly(DateTime t) => DateTime.utc(t.year, t.month, t.day);

DateTime todayDate() => dateOnly(DateTime.now());

int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;
