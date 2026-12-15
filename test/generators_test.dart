import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:revizz/features/content/data/content_pack_parser.dart';
import 'package:revizz/features/content/domain/exercise.dart';
import 'package:revizz/features/generators/domain/default_generators.dart';
import 'package:revizz/features/generators/domain/exercise_generator.dart';

void main() {
  final registry = defaultGenerators();
  final pack = ContentPackParser(ExerciseRegistry.defaults())
      .parse(File('content/pack.json').readAsStringSync());
  final notions = {for (final l in pack.lessons) l.notion};
  final subjects = {for (final s in pack.subjects) s.id};

  test('every generator belongs to a subject and a course sheet', () {
    for (final g in registry.generators) {
      expect(subjects, contains(g.subjectId), reason: g.id);
      expect(notions, contains(g.notion), reason: g.id);
      expect(g.id, startsWith('gen-'));
    }
  });

  test('generated exercises accept their own answer, many times', () {
    final random = Random(42);
    for (var round = 0; round < 300; round++) {
      for (final g in registry.generators) {
        final e = g.generate(random) as ShortAnswerExercise;
        expect(e.id, g.id);
        expect(e.isCorrect(e.answers.first), isTrue, reason: e.question);
        final wrong = e.tolerance == null
            ? '${e.answers.first}9'
            : '${double.parse(e.answers.first) + 0.1}';
        expect(e.isCorrect(wrong), isFalse, reason: e.question);
        expect(e.explanation.length, lessThan(600), reason: e.explanation);
        expect(e.question.length, lessThan(600));
      }
    }
  });

  test('values change from one session to the next', () {
    final random = Random(1);
    final g = registry.generators.first;
    final questions = {
      for (var i = 0; i < 20; i++)
        (g.generate(random) as ShortAnswerExercise).question,
    };
    expect(questions.length, greaterThan(5));
  });

  test('refresh only touches generated exercises', () {
    final random = Random(3);
    final plain = pack.exercises.first;
    expect(registry.refresh(plain, random), same(plain));
    final generated = registry.sample(random, subjects).first;
    expect(registry.refresh(generated, random).id, generated.id);
  });

  test('a few known values', () {
    expect(gcd(84, 36), 12);
    expect(inverseMod(3, 40), 27);
    expect(inverseMod(4, 26), isNull);
    expect(powMod(4, 3, 33), 31);
    expect(plain(0.25), '0.25');
    expect(fr(2.0), '2');
    expect(fr(1.5), '1,5');
  });
}
