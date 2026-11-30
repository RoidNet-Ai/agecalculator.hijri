import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar/hijri_calendar_service.dart';
import '../../core/calendar/ymd.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_store.dart';
import '../../core/widgets/calendar_toggle.dart';
import '../../core/widgets/date_field.dart';
import '../../core/widgets/date_pickers.dart';
import '../../core/widgets/date_text.dart';
import 'difference_card.dart';
import 'events_card.dart';

class ConvertPage extends ConsumerStatefulWidget {
  const ConvertPage({super.key});

  @override
  ConsumerState<ConvertPage> createState() => _ConvertPageState();
}

class _ConvertPageState extends ConsumerState<ConvertPage> {
  bool _fromHijri = false;
  DateTime _date = todayDate();

  Future<void> _pick() async {
    final picked = await pickDate(
      context,
      hijri: _fromHijri,
      initial: _date,
      hijriAdjust: ref.read(appProvider).hijriAdjust,
      first: DateTime.utc(1900, 1, 1),
      last: DateTime.utc(2100, 12, 31),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final adjust = ref.watch(appProvider.select((a) => a.hijriAdjust));

    final today = todayDate();
    final todayH = HijriCal.fromGregorian(today, adjust: adjust);

    final source = dateIn(s, _date, hijri: _fromHijri, adjust: adjust);
    final target = dateIn(s, _date, hijri: !_fromHijri, adjust: adjust);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('convertTitle'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('todayIs'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.weekday(today.weekday),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.hijriDate(todayH.y, todayH.m, todayH.d),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      s.gregorianDate(today),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            CalendarToggle(
              hijri: _fromHijri,
              onChanged: (v) => setState(() => _fromHijri = v),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  s.t(_fromHijri ? 'hijriToGregorian' : 'gregorianToHijri'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            DateField(
              label: s.t('pickDate'),
              primary: source,
              secondary: s.weekday(_date.weekday),
              onTap: _pick,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.t('result'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          target,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: s.t('copy'),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: target));
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(s.t('copied'))));
                      }
                    },
                    icon: Icon(
                      Icons.copy_rounded,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            EventsCard(adjust: adjust),
            const SizedBox(height: 16),
            const DifferenceCard(),
          ],
        ),
      ),
    );
  }
}
