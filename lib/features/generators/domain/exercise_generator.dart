import 'dart:math';

import '../../content/domain/exercise.dart';

/// Makes a fresh exercise on each call: same skill, new values.
///
/// The [id] is stable, so spaced repetition follows the skill across
/// sessions; [notion] matches a course sheet, so "practice this sheet"
/// includes it.
abstract class ExerciseGenerator {
  const ExerciseGenerator();

  String get id;
  String get subjectId;
  String get notion;

  Exercise generate(Random random);

  /// A typed answer for this generator's skill.
  ShortAnswerExercise answer({
    required String question,
    required List<String> answers,
    required String explanation,
    String? code,
    double? tolerance,
  }) => ShortAnswerExercise(
    id: id,
    subjectId: subjectId,
    notion: notion,
    explanation: explanation,
    code: code,
    question: question,
    answers: answers,
    tolerance: tolerance,
  );
}

/// The generators the app knows, by exercise id.
///
/// A new generator is one more entry in the list given to the constructor.
class GeneratorRegistry {
  GeneratorRegistry(List<ExerciseGenerator> generators)
    : _byId = {for (final g in generators) g.id: g};

  final Map<String, ExerciseGenerator> _byId;

  Iterable<ExerciseGenerator> get generators => _byId.values;

  /// One exercise per generator whose subject is in [subjectIds].
  List<Exercise> sample(Random random, Set<String> subjectIds) => [
    for (final g in generators)
      if (subjectIds.contains(g.subjectId)) g.generate(random),
  ];

  /// New values for a generated exercise; any other is returned as is.
  Exercise refresh(Exercise exercise, Random random) =>
      _byId[exercise.id]?.generate(random) ?? exercise;
}

/// Picks one item of [items].
T pick<T>(Random random, List<T> items) => items[random.nextInt(items.length)];

/// An int in [min]..[max], both included.
int between(Random random, int min, int max) =>
    min + random.nextInt(max - min + 1);

/// [value] rounded to [digits] decimals, written the French way: `0,25`.
String fr(num value, [int digits = 2]) =>
    plain(value, digits).replaceAll('.', ',');

/// [value] rounded to [digits] decimals, without useless zeros: `0.25`.
String plain(num value, [int digits = 2]) {
  var s = value.toStringAsFixed(digits);
  if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  return s == '-0' ? '0' : s;
}

int gcd(int a, int b) => b == 0 ? a.abs() : gcd(b, a % b);

/// [base]^[exp] mod [m], by repeated squaring.
int powMod(int base, int exp, int m) =>
    BigInt.from(base).modPow(BigInt.from(exp), BigInt.from(m)).toInt();

/// The inverse of [a] modulo [n], or null when gcd(a, n) ≠ 1.
int? inverseMod(int a, int n) {
  for (var d = 1; d < n; d++) {
    if (a * d % n == 1) return d;
  }
  return null;
}
