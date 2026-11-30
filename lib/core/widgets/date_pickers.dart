import 'package:material_ui/material_ui.dart';

import '../calendar/hijri_calendar_service.dart';
import '../calendar/ymd.dart';
import '../l10n/strings.dart';

/// Picks a date in the chosen calendar and returns it as a Gregorian date
/// (UTC midnight), or null if dismissed.
Future<DateTime?> pickDate(
  BuildContext context, {
  required bool hijri,
  required DateTime? initial,
  required int hijriAdjust,
  DateTime? first,
  DateTime? last,
}) async {
  final firstDate = first ?? DateTime.utc(1900, 1, 1);
  final lastDate = last ?? DateTime.utc(2100, 12, 31);
  final start = initial ?? todayDate();

  if (!hijri) {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(start.year, start.month, start.day),
      firstDate: DateTime(firstDate.year, firstDate.month, firstDate.day),
      lastDate: DateTime(lastDate.year, lastDate.month, lastDate.day),
    );
    return picked == null ? null : dateOnly(picked);
  }

  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _HijriPickerSheet(
      initial: HijriCal.fromGregorian(start, adjust: hijriAdjust),
      adjust: hijriAdjust,
      first: firstDate,
      last: lastDate,
    ),
  );
}

class _HijriPickerSheet extends StatefulWidget {
  const _HijriPickerSheet({
    required this.initial,
    required this.adjust,
    required this.first,
    required this.last,
  });

  final Ymd initial;
  final int adjust;
  final DateTime first;
  final DateTime last;

  @override
  State<_HijriPickerSheet> createState() => _HijriPickerSheetState();
}

class _HijriPickerSheetState extends State<_HijriPickerSheet> {
  late int _y = widget.initial.y;
  late int _m = widget.initial.m;
  late int _d = widget.initial.d;

  late final int _minYear = HijriCal.fromGregorian(
    widget.first,
    adjust: widget.adjust,
  ).y;
  late final int _maxYear = HijriCal.fromGregorian(
    widget.last,
    adjust: widget.adjust,
  ).y;

  int get _maxDay => HijriCal.monthLength(_y, _m);

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    if (_d > _maxDay) _d = _maxDay;

    DropdownMenuItem<int> item(int v, String label) =>
        DropdownMenuItem(value: v, child: Text(label));

    final preview = HijriCal.toGregorian(
      Ymd(_y, _m, _d),
      adjust: widget.adjust,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.t('hijri'),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<int>(
                  initialValue: _d,
                  decoration: InputDecoration(labelText: s.t('day')),
                  items: [for (var i = 1; i <= _maxDay; i++) item(i, '$i')],
                  onChanged: (v) => setState(() => _d = v ?? _d),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 6,
                child: DropdownButtonFormField<int>(
                  initialValue: _m,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: s.t('month')),
                  items: [
                    for (var i = 1; i <= 12; i++) item(i, s.hijriMonth(i)),
                  ],
                  onChanged: (v) => setState(() => _m = v ?? _m),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: DropdownButtonFormField<int>(
                  initialValue: _y,
                  decoration: InputDecoration(labelText: s.t('year')),
                  items: [
                    for (var i = _maxYear; i >= _minYear; i--) item(i, '$i'),
                  ],
                  onChanged: (v) => setState(() => _y = v ?? _y),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            s.fullGregorian(preview),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (preview.isBefore(dateOnly(widget.first)) ||
                  preview.isAfter(dateOnly(widget.last))) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(s.t('invalidDate'))));
                return;
              }
              Navigator.pop(context, preview);
            },
            child: Text(s.t('ok')),
          ),
        ],
      ),
    );
  }
}
