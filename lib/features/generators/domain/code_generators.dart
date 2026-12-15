import 'dart:math';

import '../../content/domain/exercise.dart';
import 'exercise_generator.dart';

/// Predict-the-output and by-hand computations on code (R3.01, R3.02,
/// R3.07), plus project workload (R3.10).

class Ean13Generator extends ExerciseGenerator {
  const Ean13Generator();

  @override
  String get id => 'gen-r307-ean13';
  @override
  String get subjectId => 'R3.07';
  @override
  String get notion => 'R3.07 · Code-barres EAN-13';

  @override
  Exercise generate(Random random) {
    final digits = [
      ...'${between(random, 300, 379)}'.split('').map(int.parse),
      for (var i = 0; i < 9; i++) random.nextInt(10),
    ];
    final terms = [
      for (var i = 0; i < 12; i++) i.isEven ? digits[i] : 3 * digits[i],
    ];
    final s = terms.fold(0, (a, b) => a + b);
    final key = (10 - s % 10) % 10;
    return answer(
      question: 'Calcule la clé de contrôle EAN-13 de **${digits.join()}**.',
      answers: ['$key'],
      explanation:
          'Rangs impairs × 1, rangs pairs × 3 : S = '
          '${terms.join(' + ')} = $s. Clé = (10 − $s MOD 10) MOD 10 = '
          '(10 − ${s % 10}) MOD 10 = **$key**.',
    );
  }
}

class InvoiceNumberGenerator extends ExerciseGenerator {
  const InvoiceNumberGenerator();

  @override
  String get id => 'gen-r307-facture';
  @override
  String get subjectId => 'R3.07';
  @override
  String get notion => 'R3.07 · Fonction : numéro de facture';

  @override
  Exercise generate(Random random) {
    final year = between(random, 2025, 2027);
    final month = between(random, 1, 12);
    String two(int v) => v.toString().padLeft(2, '0');
    final prefix = '$year${two(month)}';
    final previous = month == 1 ? '${year - 1}12' : '$year${two(month - 1)}';
    final none = random.nextInt(3) == 0;
    final last = between(random, 1, 140);
    final next = none ? 1 : last + 1;
    final result = '$prefix${next.toString().padLeft(3, '0')}';
    final table = none
        ? 'le dernier numéro de la table est $previous${'$last'.padLeft(3, '0')}'
        : 'le plus grand numéro du mois est $prefix${'$last'.padLeft(3, '0')}';
    return answer(
      question:
          'Nous sommes le 15/${two(month)}/$year et $table. Quel numéro '
          'renvoie `genereFacture` (format AAAAMMXXX) ?',
      answers: [result],
      explanation: none
          ? 'Préfixe $prefix : aucun numéro ne commence par lui, MAX renvoie '
                'NULL, on part de ${prefix}000 et on ajoute 1 : **$result**. '
                'Le compteur repart à 001 chaque mois.'
          : 'Préfixe $prefix : MAX(NO_FCT) LIKE \'$prefix%\' donne '
                '$prefix${'$last'.padLeft(3, '0')}, + 1 → **$result**.',
    );
  }
}

class SqlFunctionGenerator extends ExerciseGenerator {
  const SqlFunctionGenerator();

  @override
  String get id => 'gen-r307-fonctions';
  @override
  String get subjectId => 'R3.07';
  @override
  String get notion => 'R3.07 · Fonctions SQL utiles';

  @override
  Exercise generate(Random random) {
    switch (random.nextInt(3)) {
      case 0:
        final a = between(random, 20, 999);
        final b = between(random, 3, 12);
        final div = random.nextBool();
        final r = div ? a ~/ b : a % b;
        final expr = div ? '$a DIV $b' : 'MOD($a, $b)';
        return answer(
          question: 'Que renvoie `SELECT $expr;` ?',
          answers: ['$r'],
          explanation:
              '$a = $b × ${a ~/ b} + ${a % b}. DIV donne le '
              'quotient entier, MOD le reste : **$r**.',
        );
      case 1:
        final n = between(random, 1, 999);
        final width = between(random, 4, 6);
        final r = '$n'.padLeft(width, '0');
        return answer(
          question: 'Que renvoie `SELECT LPAD($n, $width, \'0\');` ?',
          answers: [r, "'$r'"],
          explanation:
              'LPAD complète à gauche jusqu\'à $width caractères : '
              '**$r**.',
        );
      default:
        final word = pick(random, [
          'PROCEDURE',
          'TRANSACTION',
          'CURSEUR',
          'DECLENCHEUR',
          'FACTURE',
        ]);
        final start = between(random, 1, 4);
        final len = between(random, 2, 4);
        final r = word.substring(start - 1, start - 1 + len);
        return answer(
          question:
              'Que renvoie `SELECT SUBSTRING(\'$word\', $start, $len);` ?',
          answers: [r, "'$r'"],
          explanation:
              'En SQL les positions commencent à 1 : $len caractères '
              'à partir du n° $start → **$r**.',
        );
    }
  }
}

class SqlAggregateGenerator extends ExerciseGenerator {
  const SqlAggregateGenerator();

  @override
  String get id => 'gen-r307-agregats';
  @override
  String get subjectId => 'R3.07';
  @override
  String get notion => 'R3.07 · Requêtes et agrégats';

  @override
  Exercise generate(Random random) {
    const names = ['Lina', 'Tom', 'Inès', 'Hugo'];
    const courses = ['BD', 'Web', 'Java'];
    final rows = [
      for (var i = 0; i < 6; i++)
        (pick(random, names), pick(random, courses), between(random, 4, 19)),
    ];
    final table = [
      'etudiant | matiere | note',
      for (final (n, c, v) in rows) '${n.padRight(8)} | ${c.padRight(7)} | $v',
    ].join('\n');
    final seuil = between(random, 8, 14);
    final course = rows[random.nextInt(6)].$2;
    final (query, value, how) = switch (random.nextInt(3)) {
      0 => (
        'SELECT COUNT(*) FROM notes WHERE note >= $seuil;',
        rows.where((r) => r.$3 >= seuil).length,
        'On compte les lignes dont la note est ≥ $seuil',
      ),
      1 => (
        "SELECT MAX(note) FROM notes WHERE matiere = '$course';",
        rows.where((r) => r.$2 == course).map((r) => r.$3).reduce(max),
        'On garde les lignes de $course (WHERE) puis on prend la plus grande',
      ),
      _ => (
        'SELECT COUNT(DISTINCT etudiant) FROM notes;',
        rows.map((r) => r.$1).toSet().length,
        'On compte les étudiants différents, chacun une seule fois',
      ),
    };
    return answer(
      question: 'Table `notes` ci-dessous. Que renvoie `$query` ?',
      code: table,
      answers: ['$value'],
      explanation:
          '$how : **$value**. WHERE filtre les lignes avant '
          'l\'agrégat.',
    );
  }
}

class PhpLoopGenerator extends ExerciseGenerator {
  const PhpLoopGenerator();

  @override
  String get id => 'gen-r301-boucle';
  @override
  String get subjectId => 'R3.01';
  @override
  String get notion => 'R3.01 · Bases de PHP';

  @override
  Exercise generate(Random random) {
    if (random.nextBool()) {
      final start = between(random, 0, 5);
      final step = between(random, 2, 4);
      final end = start + step * between(random, 2, 4) + random.nextInt(step);
      final values = [for (var i = start; i <= end; i += step) i];
      return answer(
        question: 'Qu\'affiche ce code PHP ?',
        code:
            'for (\$i = $start; \$i <= $end; \$i += $step) {\n'
            '    echo \$i . " ";\n}',
        answers: [values.join(' ')],
        explanation:
            '\$i part de $start et avance de $step tant qu\'il '
            'reste ≤ $end : **${values.join(' ')}**.',
      );
    }
    final t = [for (var i = 0; i < 5; i++) between(random, 1, 20)];
    final k = between(random, 5, 14);
    final sum = t.where((v) => v > k).fold(0, (a, b) => a + b);
    return answer(
      question: 'Qu\'affiche ce code PHP ?',
      code:
          '\$t = [${t.join(', ')}];\n\$s = 0;\n'
          'foreach (\$t as \$v) {\n    if (\$v > $k) {\n        \$s += \$v;\n'
          '    }\n}\necho \$s;',
      answers: ['$sum'],
      explanation:
          'On additionne les valeurs strictement supérieures à $k : '
          '${t.where((v) => v > k).join(' + ').ifEmpty('aucune')} = **$sum**.',
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

class StackQueueGenerator extends ExerciseGenerator {
  const StackQueueGenerator();

  @override
  String get id => 'gen-r302-pile-file';
  @override
  String get subjectId => 'R3.02';
  @override
  String get notion => 'R3.02 · Piles et files';

  @override
  Exercise generate(Random random) {
    final stack = random.nextBool();
    final content = <String>[];
    final code = <String>[
      stack
          ? 'Deque<String> s = new ArrayDeque<>();'
          : 'Queue<String> s = new LinkedList<>();',
    ];
    var letter = 0;
    for (var i = 0; i < 7; i++) {
      if (content.length > 1 && random.nextInt(3) == 0) {
        code.add(stack ? 's.pop();' : 's.poll();');
        stack ? content.removeLast() : content.removeAt(0);
      } else {
        final x = String.fromCharCode(65 + letter++);
        code.add(stack ? 's.push("$x");' : 's.offer("$x");');
        content.add(x);
      }
    }
    final top = stack ? content.last : content.first;
    code.add('System.out.println(s.peek());');
    return answer(
      question: 'Qu\'affiche ce code ?',
      code: code.join('\n'),
      answers: [top],
      explanation: stack
          ? 'Pile (LIFO) : il reste ${content.join(', ')} (bas → sommet). '
                'peek lit le sommet : **$top**.'
          : 'File (FIFO) : il reste ${content.join(', ')} (tête → queue). '
                'peek lit la tête : **$top**.',
    );
  }
}

class BstTraversalGenerator extends ExerciseGenerator {
  const BstTraversalGenerator();

  @override
  String get id => 'gen-r302-abr';
  @override
  String get subjectId => 'R3.02';
  @override
  String get notion => 'R3.02 · Récursivité et arbres';

  @override
  Exercise generate(Random random) {
    final values = <int>{};
    while (values.length < 6) {
      values.add(between(random, 1, 60));
    }
    final root = _Node(values.first);
    for (final v in values.skip(1)) {
      root.insert(v);
    }
    final prefix = random.nextBool();
    final order = <int>[];
    prefix ? root.prefix(order) : root.postfix(order);
    final name = prefix ? 'préfixe' : 'postfixe';
    return answer(
      question:
          'On insère dans un ABR vide, dans cet ordre : '
          '${values.join(', ')}. Donne le parcours $name.',
      answers: [order.join(' ')],
      explanation:
          'Arbre obtenu : ${root.describe()}. Parcours $name '
          '(${prefix ? 'racine, gauche, droite' : 'gauche, droite, racine'}) : '
          '**${order.join(' ')}**.',
    );
  }
}

class _Node {
  _Node(this.value);

  final int value;
  _Node? left;
  _Node? right;

  void insert(int v) {
    if (v < value) {
      left == null ? left = _Node(v) : left!.insert(v);
    } else {
      right == null ? right = _Node(v) : right!.insert(v);
    }
  }

  void prefix(List<int> out) {
    out.add(value);
    left?.prefix(out);
    right?.prefix(out);
  }

  void postfix(List<int> out) {
    left?.postfix(out);
    right?.postfix(out);
    out.add(value);
  }

  String describe() {
    if (left == null && right == null) return '$value';
    return '$value(${left?.describe() ?? '·'}, ${right?.describe() ?? '·'})';
  }
}

class RecursionGenerator extends ExerciseGenerator {
  const RecursionGenerator();

  @override
  String get id => 'gen-r302-recursion';
  @override
  String get subjectId => 'R3.02';
  @override
  String get notion => 'R3.02 · Récursivité et arbres';

  @override
  Exercise generate(Random random) {
    if (random.nextBool()) {
      final n = between(random, 100, 99999);
      final digits = '$n'.split('').map(int.parse).toList();
      final sum = digits.fold(0, (a, b) => a + b);
      return answer(
        question: 'Que renvoie `f($n)` ?',
        code:
            'static int f(int n) {\n    if (n < 10) return n;\n'
            '    return n % 10 + f(n / 10);\n}',
        answers: ['$sum'],
        explanation:
            'f ajoute le dernier chiffre puis rappelle f sans lui : '
            'somme des chiffres = ${digits.reversed.join(' + ')} = **$sum**.',
      );
    }
    final g = between(random, 2, 9);
    final a = g * between(random, 2, 15);
    final b = g * between(random, 2, 15);
    final steps = <String>[];
    var (x, y) = (a, b);
    while (y != 0) {
      steps.add('g($x, $y)');
      (x, y) = (y, x % y);
    }
    steps.add('g($x, 0)');
    return answer(
      question: 'Que renvoie `g($a, $b)` ?',
      code:
          'static int g(int a, int b) {\n    if (b == 0) return a;\n'
          '    return g(b, a % b);\n}',
      answers: ['$x'],
      explanation:
          'C\'est l\'algorithme d\'Euclide (PGCD) : '
          '${steps.join(' → ')} = **$x**.',
    );
  }
}

class WorkloadGenerator extends ExerciseGenerator {
  const WorkloadGenerator();

  @override
  String get id => 'gen-r310-jour-homme';
  @override
  String get subjectId => 'R3.10';
  @override
  String get notion => 'Jour·homme et durée des tâches (Gestion de projets)';

  @override
  Exercise generate(Random random) {
    switch (random.nextInt(3)) {
      case 0:
        final d = pick(random, [0.5, 1.0, 1.5, 2.0]);
        final p = between(random, 2, 6);
        return answer(
          question:
              'Une réunion dure ${fr(d)} jour avec $p personnes. '
              'Quelle charge, en jours·homme ?',
          answers: [plain(d * p)],
          tolerance: 0.001,
          explanation:
              'Durée imposée : charge = durée × personnes = '
              '${fr(d)} × $p = **${fr(d * p)} j·h**.',
        );
      case 1:
        final people = pick(random, [1.5, 2.0, 2.5, 3.0, 4.0]);
        final days = between(random, 2, 6);
        final load = people * days;
        return answer(
          question:
              'Une tâche de ${fr(load)} j·h doit tenir en $days jours. '
              'Combien de personnes à temps plein faut-il ?',
          answers: [plain(people)],
          tolerance: 0.001,
          explanation:
              'Délai imposé : personnes = charge ÷ délai = '
              '${fr(load)} ÷ $days = **${fr(people)}**.',
        );
      default:
        final load = between(random, 1, 8);
        final rate = pick(random, [20, 25, 50]);
        final days = load * 100 / rate;
        return answer(
          question:
              'Une tâche de $load j·h, une seule personne disponible à '
              '$rate %. Combien de jours dure-t-elle ?',
          answers: [plain(days)],
          tolerance: 0.001,
          explanation:
              'Moyens contraints : durée = charge ÷ (personnes × '
              'disponibilité) = $load ÷ (1 × ${fr(rate / 100)}) = '
              '**${fr(days)} jours**.',
        );
    }
  }
}

const codeGenerators = <ExerciseGenerator>[
  Ean13Generator(),
  InvoiceNumberGenerator(),
  SqlFunctionGenerator(),
  SqlAggregateGenerator(),
  PhpLoopGenerator(),
  StackQueueGenerator(),
  BstTraversalGenerator(),
  RecursionGenerator(),
  WorkloadGenerator(),
];
