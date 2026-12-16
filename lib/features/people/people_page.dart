import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar/age_calculator.dart';
import '../../core/calendar/ymd.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_store.dart';
import '../../core/widgets/native_ad_tile.dart';

enum _Sort { next, name, age }

class PeoplePage extends ConsumerStatefulWidget {
  const PeoplePage({super.key});

  @override
  ConsumerState<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends ConsumerState<PeoplePage> {
  _Sort _sort = _Sort.next;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final app = ref.watch(appProvider);
    final today = todayDate();

    final entries = <({Person person, AgeReport report})>[];
    for (final p in app.people) {
      final r = AgeReport.compute(p.birth, today, hijriAdjust: app.hijriAdjust);
      if (r != null) entries.add((person: p, report: r));
    }
    entries.sort(
      (a, b) => switch (_sort) {
        _Sort.next => a.report.nextGregorian.daysUntil.compareTo(
          b.report.nextGregorian.daysUntil,
        ),
        _Sort.name => a.person.name.toLowerCase().compareTo(
          b.person.name.toLowerCase(),
        ),
        _Sort.age => a.person.birth.compareTo(b.person.birth),
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('peopleTitle')),
        actions: [
          PopupMenuButton<_Sort>(
            tooltip: s.t('sortBy'),
            icon: const Icon(Icons.sort_rounded),
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => [
              PopupMenuItem(value: _Sort.next, child: Text(s.t('sortNext'))),
              PopupMenuItem(value: _Sort.name, child: Text(s.t('sortName'))),
              PopupMenuItem(value: _Sort.age, child: Text(s.t('sortAge'))),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        focusElevation: 0,
        focusColor: Colors.transparent,
        onPressed: () => context.push('/person/new'),
        icon: const Icon(Icons.add_rounded),
        label: Text(s.t('addPerson')),
      ),
      body: SafeArea(
        child: entries.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cake_outlined,
                        size: 64,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.t('peopleEmptyTitle'),
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.t('peopleEmptyBody'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                // One labelled native ad in the list (after the 2nd
                // person); collapses to nothing when unfilled/Pro.
                itemCount: entries.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final adIndex = entries.length < 2 ? entries.length : 2;
                  if (i == adIndex) return const NativeAdTile();
                  final e = entries[i > adIndex ? i - 1 : i];
                  return _PersonTile(person: e.person, report: e.report);
                },
              ),
      ),
    );
  }
}

class _PersonTile extends ConsumerWidget {
  const _PersonTile({required this.person, required this.report});
  final Person person;
  final AgeReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final next = report.nextGregorian;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/person/${person.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
            children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
                child: Text(person.name.characters.first.toUpperCase()),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      s.ageText(
                        report.gregorian.years,
                        report.gregorian.months,
                        report.gregorian.days,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: next.isToday
                      ? scheme.tertiaryContainer
                      : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  next.isToday
                      ? s.t('birthdayIsToday')
                      : s.count('day', next.daysUntil),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ],
              ),
              // Clear text actions, never icon-only.
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => context.push('/person/${person.id}'),
                    child: Text(s.t('edit')),
                  ),
                  TextButton(
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          content: Text(
                            s.t('deleteConfirmNamed', {'name': person.name}),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(s.t('cancel')),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(s.t('delete')),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) {
                        ref
                            .read(appProvider.notifier)
                            .deletePerson(person.id);
                      }
                    },
                    child: Text(s.t('delete')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
