import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/calendar/age_calculator.dart';
import '../../core/calendar/ymd.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_store.dart';
import '../../core/widgets/calendar_toggle.dart';
import '../../core/widgets/date_field.dart';
import '../../core/widgets/date_pickers.dart';
import '../../core/widgets/date_text.dart';
import '../calculator/result_view.dart';

/// Add a birthday (id == null) or view and edit a saved one.
class PersonPage extends ConsumerStatefulWidget {
  const PersonPage({super.key, this.personId});
  final String? personId;

  @override
  ConsumerState<PersonPage> createState() => _PersonPageState();
}

class _PersonPageState extends ConsumerState<PersonPage> {
  final _name = TextEditingController();
  DateTime? _birth;
  bool _hijri = false;
  bool _nameError = false;
  bool _dateError = false;
  Person? _existing;

  @override
  void initState() {
    super.initState();
    final id = widget.personId;
    if (id != null) {
      final found = ref.read(appProvider).people.where((p) => p.id == id);
      if (found.isNotEmpty) {
        _existing = found.first;
        _name.text = _existing!.name;
        _birth = _existing!.birth;
        _hijri = _existing!.hijriInput;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickBirth() async {
    final picked = await pickDate(
      context,
      hijri: _hijri,
      initial: _birth ?? DateTime.utc(2000, 1, 1),
      hijriAdjust: ref.read(appProvider).hijriAdjust,
      last: todayDate(),
    );
    if (picked != null) {
      setState(() {
        _birth = picked;
        _dateError = false;
      });
    }
  }

  void _save() {
    final name = _name.text.trim();
    setState(() {
      _nameError = name.isEmpty;
      _dateError = _birth == null;
    });
    if (name.isEmpty || _birth == null) return;
    final ctrl = ref.read(appProvider.notifier);
    ctrl.savePerson(
      Person(
        id: _existing?.id ?? ctrl.newId(),
        name: name,
        birth: _birth!,
        hijriInput: _hijri,
      ),
    );
    context.pop();
  }

  Future<void> _delete() async {
    final s = context.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(s.t('deleteConfirm')),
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
    if (ok == true && mounted) {
      ref.read(appProvider.notifier).deletePerson(_existing!.id);
      context.pop();
    }
  }

  void _share(AgeReport report) {
    final s = context.s;
    final text = s.t('shareAge', {
      'name': _name.text.trim(),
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
      'days': s.count('day', report.nextGregorian.daysUntil),
      'app': s.t('appShort'),
    });
    SharePlus.instance.share(
      ShareParams(text: '$text\n${AppConfig.playStoreUrl}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final adjust = ref.watch(appProvider.select((a) => a.hijriAdjust));
    final birth = _birth;
    final report = birth == null
        ? null
        : AgeReport.compute(birth, todayDate(), hijriAdjust: adjust);
    final texts = birth == null
        ? null
        : dateBothWays(s, birth, hijriFirst: _hijri, adjust: adjust);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t(_existing == null ? 'addPerson' : 'editPerson')),
        actions: [
          if (report != null && _existing != null)
            IconButton(
              tooltip: s.t('share'),
              onPressed: () => _share(report),
              icon: const Icon(Icons.ios_share_rounded),
            ),
          if (_existing != null)
            IconButton(
              tooltip: s.t('delete'),
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: s.t('nameHint'),
                errorText: _nameError ? s.t('nameRequired') : null,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text(s.t('enterIn'))),
                CalendarToggle(
                  hijri: _hijri,
                  onChanged: (v) => setState(() => _hijri = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DateField(
              label: s.t('dateOfBirth'),
              primary: texts?.$1 ?? s.t('chooseBirth'),
              secondary: _dateError ? s.t('dateRequired') : texts?.$2,
              icon: Icons.cake_outlined,
              onTap: _pickBirth,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: Text(s.t('save'))),
            if (report != null) ...[
              const SizedBox(height: 20),
              ResultView(report: report),
            ],
          ],
        ),
      ),
    );
  }
}
