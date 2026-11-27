import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';

/// Gregorian / Hijri segmented switch.
class CalendarToggle extends StatelessWidget {
  const CalendarToggle({
    super.key,
    required this.hijri,
    required this.onChanged,
  });

  final bool hijri;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: false, label: Text(context.tr('gregorian'))),
        ButtonSegment(value: true, label: Text(context.tr('hijri'))),
      ],
      selected: {hijri},
      onSelectionChanged: (v) => onChanged(v.first),
    );
  }
}
