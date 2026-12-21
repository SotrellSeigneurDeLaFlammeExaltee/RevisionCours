import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:revizz/features/content/data/content_pack_parser.dart';
import 'package:revizz/features/content/domain/exercise.dart';

/// Same rule as `tool/content/kit.py`: the right choice of a MCQ must not
/// be spotted by its length alone.
bool givesAway(McqExercise e) {
  final sizes = [for (final c in e.choices) c.length];
  final right = sizes.removeAt(e.answerIndex);
  final longest = sizes.reduce((a, b) => a > b ? a : b);
  return right >= 1.3 * longest && right - longest >= 12;
}

void main() {
  final pack = ContentPackParser(ExerciseRegistry.defaults())
      .parse(File('content/pack.json').readAsStringSync());

  test('no subject lets the longest choice give the answer away', () {
    for (final subject in pack.subjects) {
      final mcq = pack.exercises
          .whereType<McqExercise>()
          .where((e) => e.subjectId == subject.id)
          .toList();
      if (mcq.isEmpty) continue;
      final biased = mcq.where(givesAway).length;
      expect(
        biased / mcq.length,
        lessThanOrEqualTo(0.15),
        reason: '${subject.id} : $biased QCM sur ${mcq.length}',
      );
    }
  });

  test('the pack offers more than multiple choice', () {
    final mcq = pack.exercises.whereType<McqExercise>().length;
    expect(mcq / pack.exercises.length, lessThan(0.65));
  });

  test('every exercise belongs to a lesson, so it can be read again', () {
    final notions = {for (final l in pack.lessons) l.notion};
    expect(
      pack.exercises.where((e) => !notions.contains(e.notion)).map((e) => e.id),
      isEmpty,
    );
  });
}
