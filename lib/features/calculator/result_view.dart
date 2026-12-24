import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/calendar/age_calculator.dart';
import '../../core/calendar/milestones.dart';
import '../../core/calendar/ymd.dart';
import '../../core/famous/famous_birthdays.dart';
import '../../core/l10n/strings.dart';

/// Shared age result body, used by the calculator and the birthday detail.
class ResultView extends StatelessWidget {
  const ResultView({super.key, required this.report});

  final AgeReport report;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final g = report.gregorian;
    final h = report.hijri;
    final ms = milestonesAround(report.birth, report.target);

    final birthdayToday =
        report.nextGregorian.isToday || report.nextHijri.isToday;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (birthdayToday) ...[
          _Banner(text: s.t('birthdayToday')),
          const SizedBox(height: 12),
        ],
        // Hero: both calendars side by side in importance.
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.t('gregorianAge'),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.count('year', g.years),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (g.months > 0 || g.days > 0)
                Text(
                  s.ageText(0, g.months, g.days),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimary,
                  ),
                ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.onPrimary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('hijriAge'),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.ageText(h.years, h.months, h.days),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Section(
          title: s.t('nextBirthdays'),
          child: Column(
            children: [
              _NextRow(
                label: s.t('gregorian'),
                next: report.nextGregorian,
                dateText: s.fullGregorian(report.nextGregorian.date),
              ),
              const Divider(height: 24),
              _NextRow(
                label: s.t('hijri'),
                next: report.nextHijri,
                dateText: s.fullGregorian(report.nextHijri.date),
              ),
              const SizedBox(height: 16),
              Text(
                s.t('yearProgress'),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: report.yearProgress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Section(
          title: s.t('totalLived'),
          child: Column(
            children: [
              if (report.target == todayDate())
                _LiveSeconds(birth: report.birth, label: s.t('secondsLived')),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.2,
                children: [
                  _Stat(s.t('months'), s.group(report.totalMonthsGregorian)),
                  _Stat(s.t('weeks'), s.group(report.totalWeeks)),
                  _Stat(s.t('days'), s.group(report.totalDays)),
                  _Stat(s.t('hours'), s.group(report.totalHours)),
                  _Stat(s.t('minutes'), s.group(report.totalMinutes)),
                  _Stat(
                    '${s.t('months')} (${s.t('hijri')})',
                    s.group(report.totalMonthsHijri),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Section(
          title: s.t('aboutBirth'),
          child: Column(
            children: [
              _Fact(s.t('bornOn'), s.weekday(report.birthWeekday)),
              _Fact(s.t('gregorian'), s.gregorianDate(report.birth)),
              _Fact(
                s.t('hijriDate'),
                s.hijriDate(
                  report.birthHijri.y,
                  report.birthHijri.m,
                  report.birthHijri.d,
                ),
              ),
              _Fact(s.t('zodiacSign'), s.zodiac(report.zodiacIndex)),
              if (report.birth.month == 2 && report.birth.day == 29)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    s.t('feb29Note'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Section(
          title: s.t('milestonesTitle'),
          child: Column(
            children: [
              for (final m in [...ms.past, ...ms.upcoming])
                // One line for the milestone and one for its date, rather than
                // two columns sharing a width neither can hold: '1,000,000,000
                // Seconds' wrapped alone at 4/6, and giving the label half the
                // row only moved the wrap onto every date ('29 October 2020
                // (passed)' broke into two lines). Stacked, every row has the
                // same rhythm in every language.
                _MilestoneRow(
                  '${s.group(m.amount)} ${s.t(_unitKey(m.unit))}',
                  m.date.isBefore(report.target)
                      ? s.t('tenThousandPassed', {
                          'date': s.gregorianDate(m.date),
                        })
                      : s.t('tenThousandSoon', {
                          'date': s.gregorianDate(m.date),
                          'days': s.count(
                            'day',
                            daysBetween(report.target, m.date),
                          ),
                        }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Section(
          title: s.t('famousTitle'),
          child: FutureBuilder<List<Famous>>(
            future: famousOn(report.birth.month, report.birth.day),
            builder: (context, snap) {
              final list = (snap.data ?? const <Famous>[]).take(6).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final f in list) _Fact('${f.year}', f.name(s.code)),
                  const SizedBox(height: 6),
                  Text(
                    s.t('famousSource'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  static String _unitKey(MilestoneUnit u) => switch (u) {
    MilestoneUnit.days => 'days',
    MilestoneUnit.weeks => 'weeks',
    MilestoneUnit.hours => 'hours',
    MilestoneUnit.seconds => 'seconds',
  };
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.cake_rounded, color: scheme.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: scheme.onTertiaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _NextRow extends StatelessWidget {
  const _NextRow({
    required this.label,
    required this.next,
    required this.dateText,
  });

  final String label;
  final NextBirthday next;
  final String dateText;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(dateText, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 2),
              Text(
                s.t('turning', {'age': '${next.turningAge}'}),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            next.isToday
                ? s.t('birthdayIsToday')
                : s.t('inDays', {'days': s.count('day', next.daysUntil)}),
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A milestone row: the amount and its unit on one line, the date under it.
class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Stacked, the first line is the row's title, so the weight goes on
          // the milestone and not on the date. Bold on the date made
          // "29 October 2020 (passed)" read as the subject and "10,000 Days"
          // as its caption, which is the wrong way round.
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Seconds since birth, ticking once a second.
class _LiveSeconds extends StatefulWidget {
  const _LiveSeconds({required this.birth, required this.label});
  final DateTime birth;
  final String label;

  @override
  State<_LiveSeconds> createState() => _LiveSecondsState();
}

class _LiveSecondsState extends State<_LiveSeconds> {
  Timer? _timer;
  late int _seconds = _compute();

  int _compute() => DateTime.now()
      .difference(
        DateTime(widget.birth.year, widget.birth.month, widget.birth.day),
      )
      .inSeconds;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds = _compute());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            s.group(_seconds),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
