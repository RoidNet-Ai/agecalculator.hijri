import 'package:flutter_test/flutter_test.dart';
import 'package:age_calculator_hijri/features/quiz/questions.dart';

void main() {
  test('bank shape: ids unique, 4 choices, valid answer, sources and explanations', () {
    final ids = <String>{};
    expect(questions.length, greaterThanOrEqualTo(30));
    final cats = <String>{};
    for (final q in questions) {
      expect(ids.add(q.id), isTrue, reason: q.id);
      cats.add(q.cat);
      expect(q.choices.length, 4, reason: q.id);
      expect(q.choices.toSet().length, 4, reason: '${q.id} duplicate choices');
      expect(q.answer, inInclusiveRange(0, 3), reason: q.id);
      expect(q.expl.trim().isNotEmpty, isTrue, reason: q.id);
      expect(q.src.trim().isNotEmpty, isTrue, reason: q.id);
    }
    for (final c in ['hijri', 'age', 'concepts']) {
      expect(cats.contains(c), isTrue, reason: c);
      expect(questions.where((q) => q.cat == c).length, greaterThanOrEqualTo(10), reason: c);
    }
  });

  test('answer slots balanced between 20% and 30%', () {
    final counts = List<int>.filled(4, 0);
    for (final q in questions) {
      counts[q.answer]++;
    }
    for (final c in counts) {
      expect(c / questions.length, greaterThan(0.2));
      expect(c / questions.length, lessThan(0.3));
    }
  });

  test('correct answer strictly longest in at most 45% of questions', () {
    var longest = 0;
    for (final q in questions) {
      final lens = q.choices.map((c) => c.length).toList();
      final best = lens.reduce((a, b) => a > b ? a : b);
      if (lens[q.answer] == best && lens.where((l) => l == best).length == 1) longest++;
    }
    expect(longest / questions.length, lessThanOrEqualTo(0.45));
  });

  test('every question has a full Arabic translation', () {
    for (final q in questions) {
      final ar = q.l10n['ar'];
      expect(ar, isNotNull, reason: '${q.id} missing ar');
      expect(ar!.choices.length, q.choices.length, reason: q.id);
      expect(ar.choices.toSet().length, ar.choices.length, reason: '${q.id} duplicate ar choices');
      expect(ar.q.trim().isNotEmpty, isTrue, reason: q.id);
      expect(ar.expl.trim().isNotEmpty, isTrue, reason: q.id);
    }
  });
}
