import 'dart:math';

import '../../content/domain/exercise.dart';
import 'exercise_generator.dart';

/// R3.06: which next hop a router picks for a packet.
class NextHopGenerator extends ExerciseGenerator {
  const NextHopGenerator();

  @override
  String get id => 'gen-r306-prochain-saut';
  @override
  String get subjectId => 'R3.06';
  @override
  String get notion => 'R3.06 · Table de routage IP';

  @override
  Exercise generate(Random random) {
    final nets = ([for (var i = 1; i <= 9; i++) i]..shuffle(random)).take(5);
    final [own1, own2, far1, far2, unknown] = nets.toList();
    final gateway = '192.168.$own1.1';
    final viaRouter = '192.168.$own2.${between(random, 2, 9)}';
    final rows = <(String, String, String)>[
      ('192.168.$own1.0', '*', '192.168.$own1.254'),
      ('192.168.$own2.0', '*', '192.168.$own2.254'),
      ('192.168.$far1.0', viaRouter, '192.168.$own2.254'),
      ('192.168.$far2.0', viaRouter, '192.168.$own2.254'),
      ('Défaut', gateway, '192.168.$own1.254'),
    ];
    final host = between(random, 2, 200);
    final (dest, hop, why) = switch (random.nextInt(3)) {
      0 => (
        '192.168.$own2.$host',
        '*',
        'le réseau 192.168.$own2.0 est directement relié (P.S. `*`)',
      ),
      1 => (
        '192.168.$far1.$host',
        viaRouter,
        'la ligne 192.168.$far1.0 envoie au routeur $viaRouter',
      ),
      _ => (
        '192.168.$unknown.$host',
        gateway,
        'le réseau 192.168.$unknown.0 est absent : on prend la ligne Défaut',
      ),
    };
    final table = [
      'Réseau            P.S.            Interface',
      for (final (net, ps, itf) in rows)
        '${net.padRight(18)}${ps.padRight(16)}$itf',
    ].join('\n');
    return answer(
      question:
          'Ce routeur reçoit un paquet pour **$dest**. Quel est le prochain '
          'saut ? (une IP, ou `*` si le réseau est directement joignable)',
      code: table,
      answers: [hop],
      explanation:
          'On cherche le réseau de destination dans la table : $why. '
          'Prochain saut : **$hop**.',
    );
  }
}

/// SAE S3.01: which strings match a regular expression.
class RegexMatchGenerator extends ExerciseGenerator {
  const RegexMatchGenerator();

  @override
  String get id => 'gen-sae-regex';
  @override
  String get subjectId => 'SAE S3.01';
  @override
  String get notion => 'SAE S3.01 · Expressions régulières en Java';

  static const _cases = <(String, String, List<String>)>[
    (
      r'[A-Z][a-z]+',
      'une majuscule puis au moins une minuscule',
      ['Paul', 'paul', 'PAUL', 'Pa', 'P', 'Marie2', 'Léa', 'Rodez'],
    ),
    (
      r'\d{2}/\d{2}/\d{4}',
      '2 chiffres / 2 chiffres / 4 chiffres',
      [
        '12/05/2026',
        '1/05/2026',
        '12-05-2026',
        '12/05/26',
        '01/01/2000',
        '31/12/1999',
      ],
    ),
    (
      r'[a-z]+@[a-z]+\.fr',
      'des minuscules, @, des minuscules, puis .fr',
      [
        'leo@iut.fr',
        'Leo@iut.fr',
        'leo@iut.com',
        'leo.a@iut.fr',
        'a@b.fr',
        'tom@rodez.fr',
      ],
    ),
    (
      r'0[67]\d{8}',
      '0, puis 6 ou 7, puis 8 chiffres',
      [
        '0612345678',
        '0712345678',
        '0512345678',
        '061234567',
        '06 2345678',
        '0798765432',
      ],
    ),
    (
      r'[A-Z]{2}-\d{3}-[A-Z]{2}',
      '2 majuscules, tiret, 3 chiffres, tiret, 2 majuscules',
      [
        'AB-123-CD',
        'ab-123-cd',
        'AB123CD',
        'AB-12-CD',
        'ZZ-999-ZZ',
        'XY-007-QR',
      ],
    ),
    (
      r'\w+\s\w+',
      'un mot, un espace, un mot',
      ['bonjour toi', 'bonjour', 'a b', 'un  deux', 'x_1 y', 'trois mots ici'],
    ),
  ];

  @override
  Exercise generate(Random random) {
    final (regex, reading, pool) = pick(random, _cases);
    final strings = (List.of(pool)..shuffle(random)).take(4).toList();
    final whole = RegExp('^(?:$regex)\$');
    final ok = [for (final s in strings) whole.hasMatch(s)];
    final count = ok.where((m) => m).length;
    final java = regex.replaceAll(r'\', r'\\');
    return answer(
      question:
          'Combien de ces chaînes `s` donnent `true` pour '
          '`s.matches("$java")` ?',
      code: [for (final s in strings) '"$s"'].join('\n'),
      answers: ['$count'],
      explanation:
          'Le motif veut $reading, et `matches` exige la chaîne **entière**. '
          '${[for (var i = 0; i < 4; i++) '"${strings[i]}" ${ok[i] ? '✔' : '✘'}'].join(' · ')} '
          '→ **$count**.',
    );
  }
}

/// R3.10: shortest duration of a project, from its task network.
class CriticalPathGenerator extends ExerciseGenerator {
  const CriticalPathGenerator();

  @override
  String get id => 'gen-r310-chemin-critique';
  @override
  String get subjectId => 'R3.10';
  @override
  String get notion => 'Décomposition PBS WBS RBS CBS (Gestion de projets)';

  /// Predecessors of tasks A to F, as task indexes.
  static const _networks = [
    [
      <int>[],
      <int>[],
      [0],
      [0, 1],
      [2, 3],
      [3],
    ],
    [
      <int>[],
      [0],
      [0],
      [1],
      [1, 2],
      [3, 4],
    ],
    [
      <int>[],
      <int>[],
      [0],
      [1],
      [2, 3],
      [2],
    ],
  ];

  @override
  Exercise generate(Random random) {
    final preds = pick(random, _networks);
    final names = 'ABCDEF';
    final durations = [for (var i = 0; i < 6; i++) between(random, 1, 6)];
    final finish = List.filled(6, 0);
    final via = List<int?>.filled(6, null);
    for (var i = 0; i < 6; i++) {
      var start = 0;
      for (final p in preds[i]) {
        if (finish[p] > start) {
          start = finish[p];
          via[i] = p;
        }
      }
      finish[i] = start + durations[i];
    }
    final total = finish.reduce(max);
    final last = finish.indexOf(total);
    final path = <String>[names[last]];
    for (var p = via[last]; p != null; p = via[p]) {
      path.insert(0, names[p]);
    }
    final table = [
      'Tâche  Durée (j)  Antécédents',
      for (var i = 0; i < 6; i++)
        '  ${names[i]}       ${durations[i]}        '
            '${preds[i].isEmpty ? '–' : preds[i].map((p) => names[p]).join(', ')}',
    ].join('\n');
    return answer(
      question:
          'Avec ces tâches et leurs antécédents, quelle est la durée '
          'minimale du projet, en jours ?',
      code: table,
      answers: ['$total'],
      explanation:
          'Chaque tâche commence quand tous ses antécédents sont finis. '
          'Le chemin le plus long (chemin critique) est '
          '${path.join(' → ')} : **$total jours**. Un retard sur ces tâches '
          'retarde tout le projet.',
    );
  }
}

/// R3.02: where a key lands in a hash table.
class HashIndexGenerator extends ExerciseGenerator {
  const HashIndexGenerator();

  @override
  String get id => 'gen-r302-hachage';
  @override
  String get subjectId => 'R3.02';
  @override
  String get notion => 'R3.02 · Ensembles et tables de hachage';

  @override
  Exercise generate(Random random) {
    final a = between(random, 65, 90);
    final b = between(random, 65, 90);
    final key = String.fromCharCodes([a, b]);
    final size = pick(random, [7, 11, 13, 17]);
    final h = 31 * a + b;
    return answer(
      question:
          'Avec la fonction du cours et TAILLE = $size, dans quelle case '
          'tombe la clé **"$key"** ? (\'A\' vaut 65, \'B\' 66…)',
      code:
          'int h = 0;\n'
          'for (char c : s.toCharArray()) h = 31 * h + c;\n'
          'return Math.abs(h) % TAILLE;',
      answers: ['${h % size}'],
      explanation: 'h = 31 × $a + $b = $h, puis $h % $size = **${h % size}**.',
    );
  }
}

/// R3.09: Hill cipher on one block of two letters.
class HillGenerator extends ExerciseGenerator {
  const HillGenerator();

  @override
  String get id => 'gen-r309-hill';
  @override
  String get subjectId => 'R3.09';
  @override
  String get notion => 'R3.09 · Vigenère, Hill et Vernam';

  /// Keys whose determinant is prime with 26.
  static const _keys = [
    [3, 3, 2, 5],
    [1, 2, 3, 7],
    [2, 3, 1, 4],
    [3, 2, 5, 7],
    [1, 1, 1, 2],
    [5, 8, 17, 3],
  ];

  @override
  Exercise generate(Random random) {
    final [a, b, c, d] = pick(random, _keys);
    final x1 = random.nextInt(26);
    final x2 = random.nextInt(26);
    final y1 = (a * x1 + b * x2) % 26;
    final y2 = (c * x1 + d * x2) % 26;
    String letter(int v) => String.fromCharCode(65 + v);
    final clear = letter(x1) + letter(x2);
    final out = letter(y1) + letter(y2);
    return answer(
      question:
          'Chiffre le bloc **$clear** avec Hill, clé K = [[$a, $b], [$c, $d]] '
          '(A = 0 … Z = 25, Y = K·X mod 26).',
      answers: [out],
      explanation:
          'X = ($x1, $x2). y₁ = $a×$x1 + $b×$x2 = ${a * x1 + b * x2} ≡ $y1 ; '
          'y₂ = $c×$x1 + $d×$x2 = ${c * x1 + d * x2} ≡ $y2 (mod 26) → **$out**.',
    );
  }
}

/// R3.08: invariant law of a two-state Markov chain.
class MarkovInvariantGenerator extends ExerciseGenerator {
  const MarkovInvariantGenerator();

  @override
  String get id => 'gen-r308-markov-invariante';
  @override
  String get subjectId => 'R3.08';
  @override
  String get notion => 'R3.08 · Chaînes de Markov';

  @override
  Exercise generate(Random random) {
    final a = between(random, 1, 6) / 10;
    final b = between(random, 1, 6) / 10;
    final p1 = b / (a + b);
    return answer(
      question:
          'P = [[${fr(1 - a, 1)} ; ${fr(a, 1)}], [${fr(b, 1)} ; ${fr(1 - b, 1)}]]. '
          'Quelle est la probabilité π₁ de l\'état 1 dans la loi invariante ? '
          '(3 décimales)',
      answers: [plain(p1, 3)],
      tolerance: 0.006,
      explanation:
          'π = π·P donne π₁ × ${fr(a, 1)} = π₂ × ${fr(b, 1)}, avec π₁ + π₂ = 1. '
          'Donc π₁ = ${fr(b, 1)} / (${fr(a, 1)} + ${fr(b, 1)}) = **${fr(p1, 3)}**.',
    );
  }
}

const practiceGenerators = <ExerciseGenerator>[
  NextHopGenerator(),
  RegexMatchGenerator(),
  CriticalPathGenerator(),
  HashIndexGenerator(),
  HillGenerator(),
  MarkovInvariantGenerator(),
];
