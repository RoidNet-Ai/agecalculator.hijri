import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar/age_calculator.dart';
import '../../core/purchases/paywall.dart';
import '../../core/purchases/purchase_service.dart';
import '../../core/calendar/ymd.dart';
import '../../core/calendar/hijri_calendar_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/review_prompt.dart';
import '../../core/share/age_card.dart';
import '../../core/state/app_store.dart';
import '../../core/ads/ad_free.dart';
import '../../core/ads/fullscreen_ads.dart';
import '../../core/ads/rewarded_ads.dart';
import '../../core/widgets/calendar_toggle.dart';
import '../../core/widgets/date_field.dart';
import '../../core/widgets/date_pickers.dart';
import '../../core/widgets/date_text.dart';
import 'result_view.dart';

class CalculatorPage extends ConsumerStatefulWidget {
  const CalculatorPage({super.key});

  @override
  ConsumerState<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends ConsumerState<CalculatorPage> {
  late DateTime? _birth = ref.read(appProvider).lastBirth;
  late bool _hijri = ref.read(appProvider).lastHijriInput;
  DateTime? _target;

  Future<void> _pickBirth() async {
    final adjust = ref.read(appProvider).hijriAdjust;
    final picked = await pickDate(
      context,
      hijri: _hijri,
      initial: _birth ?? DateTime.utc(2000, 1, 1),
      hijriAdjust: adjust,
      last: todayDate(),
    );
    if (picked == null) return;
    setState(() => _birth = picked);
    ref.read(appProvider.notifier).rememberBirth(picked, _hijri);
    // Soft "Remove ads" offer once, after the 3rd calculation.
    if (await PurchaseService.instance.countCalculation() && mounted) {
      await showPaywall(context);
    }
  }

  Future<void> _pickTarget() async {
    final adjust = ref.read(appProvider).hijriAdjust;
    final picked = await pickDate(
      context,
      hijri: _hijri,
      initial: _target ?? todayDate(),
      hijriAdjust: adjust,
      first: _birth,
      last: DateTime.utc(2100, 12, 31),
    );
    if (picked == null) return;
    setState(() => _target = picked);
  }

  Future<void> _save(AgeReport report) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(),
    );
    if (name == null || !mounted) return;
    final ctrl = ref.read(appProvider.notifier);
    ctrl.savePerson(
      Person(
        id: ctrl.newId(),
        name: name,
        birth: report.birth,
        hijriInput: _hijri,
      ),
    );
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.tr('saved'))));
    maybeAskForReview();
    // Natural break: birthday saved.
    FullScreenAds.maybeShowInterstitial();
  }

  void _share(AgeReport report) {
    final s = context.s;
    final text = s.t('shareAgeMe', {
      'age': s.ageText(
        report.gregorian.years,
        report.gregorian.months,
        report.gregorian.days,
      ),
      'hijriAge': s.ageText(
        report.hijri.years,
        report.hijri.months,
        report.hijri.days,
      ),
      'birth': s.gregorianDate(report.birth),
      'app': s.t('appShort'),
    });
    final box = context.findRenderObject() as RenderBox?;
    shareAgeCard(
      s,
      report,
      '$text\n${AppConfig.playStoreUrl}',
      origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final adjust = ref.watch(appProvider.select((a) => a.hijriAdjust));
    final theme = Theme.of(context);

    final birth = _birth;
    final target = _target ?? todayDate();
    final report = birth == null
        ? null
        : AgeReport.compute(birth, target, hijriAdjust: adjust);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('appShort'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            // Today in both calendars, one method (HijriCal, Umm al-Qura) -
            // the same value the Convert tab shows.
            _TodayHeader(today: target, adjust: adjust),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.t('enterIn'),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                CalendarToggle(
                  hijri: _hijri,
                  onChanged: (v) {
                    setState(() => _hijri = v);
                    if (_birth != null) {
                      ref.read(appProvider.notifier).rememberBirth(_birth!, v);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Builder(
              builder: (context) {
                final texts = birth == null
                    ? null
                    : dateBothWays(
                        s,
                        birth,
                        hijriFirst: _hijri,
                        adjust: adjust,
                      );
                return DateField(
                  label: s.t('dateOfBirth'),
                  primary: texts?.$1 ?? s.t('chooseBirth'),
                  secondary: texts?.$2,
                  icon: Icons.cake_outlined,
                  onTap: _pickBirth,
                );
              },
            ),
            const SizedBox(height: 10),
            Builder(
              builder: (context) {
                final texts = dateBothWays(
                  s,
                  target,
                  hijriFirst: _hijri,
                  adjust: adjust,
                );
                return DateField(
                  label: s.t('ageOn'),
                  primary: texts.$1,
                  secondary: texts.$2,
                  onTap: _pickTarget,
                  trailing: _target == null
                      ? null
                      : TextButton(
                          onPressed: () => setState(() => _target = null),
                          child: Text(s.t('today')),
                        ),
                );
              },
            ),
            const SizedBox(height: 16),
            if (birth == null)
              _EmptyState(title: s.t('emptyTitle'), body: s.t('emptyBody'))
            else if (report == null)
              _EmptyState(
                title: s.t('birthAfterTarget'),
                body: '',
                warning: true,
              )
            else ...[
              ResultView(report: report),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _save(report),
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: Text(s.t('saveBirthday')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    tooltip: s.t('share'),
                    onPressed: () => _share(report),
                    icon: const Icon(Icons.ios_share_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _RewardedCard(),
            ],
          ],
        ),
      ),
    );
  }
}

/// Today split Hijri/Gregorian with the moon phase for the Hijri day.
class _TodayHeader extends StatelessWidget {
  const _TodayHeader({required this.today, required this.adjust});
  final DateTime today;
  final int adjust;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final h = HijriCal.fromGregorian(today, adjust: adjust);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: _half(
              theme,
              scheme,
              label: s.t('hijri'),
              value: s.hijriDate(h.y, h.m, h.d),
              icon: _moonIcon(h.d),
              iconColor: AppColors.crescentGold,
            ),
          ),
          Container(
            width: 1,
            height: 56,
            color: scheme.outlineVariant,
          ),
          Expanded(
            child: _half(
              theme,
              scheme,
              label: s.t('gregorian'),
              value: s.gregorianDate(today),
              icon: Icons.wb_sunny_outlined,
              iconColor: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _half(
    ThemeData theme,
    ColorScheme scheme, {
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 6),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall?.copyWith(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  /// Moon phase icon for a Hijri day of month (1-30).
  static IconData _moonIcon(int day) {
    if (day <= 2) return Icons.circle_outlined; // new
    if (day <= 6) return Icons.brightness_3; // waxing crescent
    if (day <= 9) return Icons.contrast; // first quarter
    if (day <= 13) return Icons.brightness_2; // waxing gibbous
    if (day <= 16) return Icons.circle; // full
    if (day <= 20) return Icons.brightness_2_outlined; // waning gibbous
    if (day <= 23) return Icons.contrast_outlined; // last quarter
    return Icons.brightness_3_outlined; // waning crescent
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.body,
    this.warning = false,
  });
  final String title;
  final String body;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 12),
      child: Column(
        children: [
          Icon(
            warning ? Icons.error_outline_rounded : Icons.cake_rounded,
            size: 64,
            color: warning ? scheme.error : scheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          if (body.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _controller = TextEditingController();
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AlertDialog(
      title: Text(s.t('saveBirthday')),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: s.t('nameHint'),
          errorText: _showError ? s.t('nameRequired') : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.t('cancel')),
        ),
        TextButton(
          onPressed: () {
            final name = _controller.text.trim();
            if (name.isEmpty) {
              setState(() => _showError = true);
              return;
            }
            Navigator.pop(context, name);
          },
          child: Text(s.t('save')),
        ),
      ],
    );
  }
}

/// Visible rewarded entry: watch a short video, no ads for 24 hours.
/// Hidden for Pro and while the ad-free day is already running.
class _RewardedCard extends StatefulWidget {
  const _RewardedCard();

  @override
  State<_RewardedCard> createState() => _RewardedCardState();
}

class _RewardedCardState extends State<_RewardedCard> {
  bool _busy = false;

  Future<void> _watch() async {
    setState(() => _busy = true);
    final ok = await RewardedAds.show();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr(ok ? 'rewardedDone' : 'rewardedFailed'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AdFree.rewardedActive,
      builder: (context, active, _) {
        if (active || PurchaseService.instance.isPro.value) {
          return const SizedBox.shrink();
        }
        final theme = Theme.of(context);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  Icons.ondemand_video_rounded,
                  color: theme.colorScheme.primary,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('rewardedTitle'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        context.tr('rewardedBody'),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: _busy ? null : _watch,
                  child: Text(context.tr('rewardedWatch')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
