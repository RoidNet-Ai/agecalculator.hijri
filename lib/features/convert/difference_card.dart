import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar/age_calculator.dart';
import '../../core/calendar/ymd.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_store.dart';
import '../../core/widgets/date_field.dart';
import '../../core/widgets/date_pickers.dart';
import '../../core/widgets/date_text.dart';

/// Gap between two dates: years, months, days and total days.
class DifferenceCard extends ConsumerStatefulWidget {
  const DifferenceCard({super.key});

  @override
  ConsumerState<DifferenceCard> createState() => _DifferenceCardState();
}

class _DifferenceCardState extends ConsumerState<DifferenceCard> {
  DateTime _from = DateTime.utc(2000, 1, 1);
  DateTime _to = todayDate();

  Future<void> _pick(bool isFrom) async {
    final picked = await pickDate(
      context,
      hijri: false,
      initial: isFrom ? _from : _to,
      hijriAdjust: ref.read(appProvider).hijriAdjust,
      first: DateTime.utc(1900, 1, 1),
      last: DateTime.utc(2100, 12, 31),
    );
    if (picked != null) {
      setState(() => isFrom ? _from = picked : _to = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final adjust = ref.watch(appProvider.select((a) => a.hijriAdjust));
    final a = _from.isBefore(_to) ? _from : _to;
    final b = _from.isBefore(_to) ? _to : _from;
    final parts = diffParts(
      Ymd(a.year, a.month, a.day),
      Ymd(b.year, b.month, b.day),
      gregorianMonthLength,
    );
    final total = daysBetween(a, b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.t('differenceTitle'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            DateField(
              label: s.t('fromDate'),
              primary: dateIn(s, _from, hijri: false, adjust: adjust),
              secondary: dateIn(s, _from, hijri: true, adjust: adjust),
              onTap: () => _pick(true),
            ),
            const SizedBox(height: 10),
            DateField(
              label: s.t('toDate'),
              primary: dateIn(s, _to, hijri: false, adjust: adjust),
              secondary: dateIn(s, _to, hijri: true, adjust: adjust),
              onTap: () => _pick(false),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.ageText(parts.years, parts.months, parts.days),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.t('totalDaysApart', {'days': s.count('day', total)}),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
