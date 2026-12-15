import 'dart:math';

import '../../content/domain/exercise.dart';
import 'exercise_generator.dart';

/// R3.08 – Probabilités: laws and computations with new values each time.
abstract class _Proba extends ExerciseGenerator {
  const _Proba();

  @override
  String get subjectId => 'R3.08';
}

int _choose(int n, int k) {
  var r = 1;
  for (var i = 1; i <= k; i++) {
    r = r * (n - k + i) ~/ i;
  }
  return r;
}

int _factorial(int n) => n <= 1 ? 1 : n * _factorial(n - 1);

/// Rounded to 3 decimals, half a thousandth of slack for truncation.
const _thousandth = 0.0011;

class BinomialProbabilityGenerator extends _Proba {
  const BinomialProbabilityGenerator();

  @override
  String get id => 'gen-r308-binomiale-p';
  @override
  String get notion => 'R3.08 · Lois discrètes usuelles';

  @override
  Exercise generate(Random random) {
    final n = between(random, 3, 6);
    final p = pick(random, [0.1, 0.2, 0.3, 0.4, 0.5]);
    final k = between(random, 0, n);
    final q = 1 - p;
    final c = _choose(n, k);
    final value = c * pow(p, k) * pow(q, n - k);
    return answer(
      question: 'X suit B($n ; ${fr(p)}). Calcule P(X = $k), arrondi à 0,001.',
      answers: [plain(value, 3)],
      tolerance: _thousandth,
      explanation:
          'P(X = $k) = C($n, $k) × ${fr(p)}^$k × ${fr(q)}^${n - k} '
          '= $c × ${fr(pow(p, k), 5)} × ${fr(pow(q, n - k), 5)} '
          '≈ **${fr(value, 3)}**.',
    );
  }
}

class BinomialMomentsGenerator extends _Proba {
  const BinomialMomentsGenerator();

  @override
  String get id => 'gen-r308-binomiale-ev';
  @override
  String get notion => 'R3.08 · Lois discrètes usuelles';

  @override
  Exercise generate(Random random) {
    final n = pick(random, [10, 20, 25, 40, 50, 100]);
    final p = pick(random, [0.1, 0.2, 0.25, 0.4, 0.5]);
    final variance = random.nextBool();
    final value = variance ? n * p * (1 - p) : n * p;
    return answer(
      question:
          'X suit B($n ; ${fr(p)}). Calcule '
          '${variance ? 'V(X)' : 'E(X)'}.',
      answers: [plain(value)],
      tolerance: 0.01,
      explanation:
          'E(X) = np = ${fr(n * p)} et V(X) = npq = $n × ${fr(p)} × '
          '${fr(1 - p)} = ${fr(n * p * (1 - p))}. Réponse : **${fr(value)}**.',
    );
  }
}

class GeometricGenerator extends _Proba {
  const GeometricGenerator();

  @override
  String get id => 'gen-r308-geometrique';
  @override
  String get notion => 'R3.08 · Lois discrètes usuelles';

  @override
  Exercise generate(Random random) {
    final p = pick(random, [0.1, 0.2, 0.25, 0.4, 0.5]);
    final k = between(random, 1, 4);
    final value = p * pow(1 - p, k - 1);
    return answer(
      question:
          'On répète un essai de succès ${fr(p)} jusqu\'au premier '
          'succès. Probabilité qu\'il arrive au rang $k (à 0,001 près) ?',
      answers: [plain(value, 3)],
      tolerance: _thousandth,
      explanation:
          'Rang du premier succès : loi géométrique G(${fr(p)}). '
          'P(X = $k) = p·q^(k−1) = ${fr(p)} × ${fr(1 - p)}^${k - 1} ≈ '
          '**${fr(value, 3)}**. Au passage, E(X) = 1/p = ${fr(1 / p)}.',
    );
  }
}

class PoissonGenerator extends _Proba {
  const PoissonGenerator();

  @override
  String get id => 'gen-r308-poisson';
  @override
  String get notion => 'R3.08 · Lois discrètes usuelles';

  @override
  Exercise generate(Random random) {
    final lambda = between(random, 1, 4);
    final k = between(random, 0, 4);
    final value = exp(-lambda) * pow(lambda, k) / _factorial(k);
    return answer(
      question:
          'En moyenne $lambda appels par heure (loi de Poisson). '
          'Probabilité d\'en recevoir exactement $k en une heure (à 0,001 '
          'près) ?',
      answers: [plain(value, 3)],
      tolerance: _thousandth,
      explanation:
          'P(X = $k) = e^(−$lambda) × $lambda^$k / $k! = '
          '${fr(exp(-lambda), 4)} × ${pow(lambda, k)} / ${_factorial(k)} ≈ '
          '**${fr(value, 3)}**.',
    );
  }
}

class UniformGenerator extends _Proba {
  const UniformGenerator();

  @override
  String get id => 'gen-r308-uniforme';
  @override
  String get notion => 'R3.08 · Lois continues';

  @override
  Exercise generate(Random random) {
    final a = between(random, 0, 10);
    final b = a + pick<int>(random, [4, 5, 8, 10, 20]);
    final c = between(random, a + 1, b - 1);
    final mean = random.nextBool();
    final value = mean ? (a + b) / 2 : (c - a) / (b - a);
    return answer(
      question: mean
          ? 'X suit la loi uniforme sur [$a ; $b]. Calcule E(X).'
          : 'X suit la loi uniforme sur [$a ; $b]. Calcule P(X ≤ $c).',
      answers: [plain(value, 3)],
      tolerance: 0.001,
      explanation: mean
          ? 'E(X) = (a + b)/2 = ($a + $b)/2 = **${fr(value, 3)}**.'
          : 'P(X ≤ $c) = (c − a)/(b − a) = ${c - a}/${b - a} = '
                '**${fr(value, 3)}**.',
    );
  }
}

class StandardizeGenerator extends _Proba {
  const StandardizeGenerator();

  @override
  String get id => 'gen-r308-centrer-reduire';
  @override
  String get notion => 'R3.08 · Loi normale';

  @override
  Exercise generate(Random random) {
    final mu = pick(random, [10, 50, 100, 500, 1000]);
    final sigma = pick(random, [2, 4, 5, 10, 20]);
    final z = pick(random, [-2.0, -1.5, -1.0, -0.5, 0.5, 1.0, 1.5, 2.0, 2.5]);
    final x = mu + z * sigma;
    return answer(
      question:
          'X suit N($mu ; σ = $sigma). On centre et on réduit : quelle '
          'valeur de Z correspond à x = ${fr(x, 1)} ?',
      answers: [plain(z, 2)],
      tolerance: 0.001,
      explanation:
          'Z = (X − μ)/σ = (${fr(x, 1)} − $mu)/$sigma = '
          '**${fr(z, 2)}**. Z suit N(0 ; 1), on lit ensuite la table.',
    );
  }
}

class SampleMeanGenerator extends _Proba {
  const SampleMeanGenerator();

  @override
  String get id => 'gen-r308-tcl';
  @override
  String get notion => 'R3.08 · Loi des grands nombres et TCL';

  @override
  Exercise generate(Random random) {
    final sigma = between(random, 2, 30);
    final n = pick(random, [4, 9, 16, 25, 36, 49, 64, 100]);
    final value = sigma / sqrt(n);
    return answer(
      question:
          'Une mesure a un écart-type σ = $sigma. Écart-type de la '
          'moyenne de $n mesures indépendantes (à 0,01 près) ?',
      answers: [plain(value)],
      tolerance: 0.006,
      explanation:
          'La moyenne de n mesures a pour écart-type σ/√n = '
          '$sigma/√$n = $sigma/${sqrt(n).round()} ≈ **${fr(value)}** : '
          'elle fluctue de moins en moins quand n grandit.',
    );
  }
}

class MarkovStepGenerator extends _Proba {
  const MarkovStepGenerator();

  @override
  String get id => 'gen-r308-markov';
  @override
  String get notion => 'R3.08 · Chaînes de Markov';

  @override
  Exercise generate(Random random) {
    final a = between(random, 1, 9) / 10;
    final b = between(random, 1, 9) / 10;
    final u = between(random, 0, 10) / 10;
    final value = u * a + (1 - u) * b;
    return answer(
      question:
          'Deux états A et B. P(A→A) = ${fr(a)}, P(B→A) = ${fr(b)}. '
          'Aujourd\'hui P(A) = ${fr(u)}. Probabilité d\'être en A demain ?',
      answers: [plain(value, 3)],
      tolerance: 0.001,
      explanation:
          'π₁ = π₀·P : P(A demain) = P(A)·P(A→A) + P(B)·P(B→A) = '
          '${fr(u)} × ${fr(a)} + ${fr(1 - u)} × ${fr(b)} = '
          '**${fr(value, 3)}**.',
    );
  }
}

const probaGenerators = <ExerciseGenerator>[
  BinomialProbabilityGenerator(),
  BinomialMomentsGenerator(),
  GeometricGenerator(),
  PoissonGenerator(),
  UniformGenerator(),
  StandardizeGenerator(),
  SampleMeanGenerator(),
  MarkovStepGenerator(),
];
