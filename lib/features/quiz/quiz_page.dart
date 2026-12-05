import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import 'questions.dart';

const _cats = ['all', 'hijri', 'age', 'concepts'];

/// Practice quiz over the local question bank. No account, no tracking:
/// the session score resets when the tab is left.
class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  String _cat = 'all';
  List<Q> _session = [];
  int _index = 0, _correct = 0, _picked = -1;

  void _start() {
    final pool = _cat == 'all'
        ? questions
        : questions.where((q) => q.cat == _cat).toList();
    final list = [...pool]..shuffle(Random());
    setState(() {
      _session = list.take(10).toList();
      _index = 0;
      _correct = 0;
      _picked = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.tr;
    if (_session.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t('quizTitle'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in _cats)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _cat == c
                        ? theme.colorScheme.primaryContainer
                        : null,
                  ),
                  onPressed: () => setState(() => _cat = c),
                  child: Text(t('cat${c[0].toUpperCase()}${c.substring(1)}')),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _start, child: Text(t('quizStart'))),
        ],
      );
    }
    if (_session.isEmpty) return const SizedBox.shrink();
    if (_index >= _session.length) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t('quizDone'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Text(
            t('quizScore', {'c': '$_correct', 'n': '${_session.length}'}),
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => setState(() => _session = []),
            child: Text(t('quizAgain')),
          ),
        ],
      );
    }
    final q = _session[_index];
    final answered = _picked >= 0;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          t('quizProgress', {'i': '${_index + 1}', 'n': '${_session.length}'}),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Text(q.q, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        for (var i = 0; i < q.choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                alignment: AlignmentDirectional.centerStart,
                backgroundColor: !answered
                    ? null
                    : i == q.answer
                    ? theme.colorScheme.primaryContainer
                    : i == _picked
                    ? theme.colorScheme.errorContainer
                    : null,
              ),
              onPressed: answered
                  ? null
                  : () => setState(() {
                      _picked = i;
                      if (i == q.answer) _correct++;
                    }),
              child: Text(q.choices[i]),
            ),
          ),
        if (answered) ...[
          const SizedBox(height: 4),
          Text(q.expl, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            '${t('quizSource')}: ${q.src}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => setState(() {
              _index++;
              _picked = -1;
            }),
            child: Text(
              t(_index + 1 == _session.length ? 'quizFinish' : 'quizNext'),
            ),
          ),
        ],
      ],
    );
  }
}
