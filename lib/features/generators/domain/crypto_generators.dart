import 'dart:math';

import '../../content/domain/exercise.dart';
import 'exercise_generator.dart';

/// R3.09 – Cryptographie: computations to train by hand.
abstract class _Crypto extends ExerciseGenerator {
  const _Crypto();

  @override
  String get subjectId => 'R3.09';
}

const _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const _words = [
  'CODE',
  'CLEF',
  'RUSE',
  'PONT',
  'LOUP',
  'VENT',
  'SOIR',
  'MUR',
  'NUIT',
  'BASE',
  'TRAIN',
  'POMME',
  'NEIGE',
  'ROUTE',
  'LIVRE',
  'SALUT',
];

String _shift(String word, List<int> keys) => String.fromCharCodes([
  for (var i = 0; i < word.length; i++)
    'A'.codeUnitAt(0) + (word.codeUnitAt(i) - 65 + keys[i % keys.length]) % 26,
]);

class CaesarGenerator extends _Crypto {
  const CaesarGenerator();

  @override
  String get id => 'gen-r309-cesar';
  @override
  String get notion => 'R3.09 · Vocabulaire et chiffrements historiques';

  @override
  Exercise generate(Random random) {
    final word = pick(random, _words);
    final k = between(random, 1, 25);
    final c = _shift(word, [k]);
    return answer(
      question:
          'Chiffre **$word** avec César, décalage **$k** (A → '
          '${_alphabet[k]}).',
      answers: [c],
      explanation:
          'Chaque lettre avance de $k rangs, modulo 26 : '
          '$word → **$c**. Pour déchiffrer, on recule de $k.',
    );
  }
}

class VigenereGenerator extends _Crypto {
  const VigenereGenerator();

  @override
  String get id => 'gen-r309-vigenere';
  @override
  String get notion => 'R3.09 · Vigenère, Hill et Vernam';

  @override
  Exercise generate(Random random) {
    final word = pick(random, _words);
    final key = pick(random, ['BAC', 'CLE', 'ABD', 'DEB', 'CAB', 'BEE']);
    final shifts = [for (final ch in key.codeUnits) ch - 65];
    final c = _shift(word, shifts);
    final steps = [
      for (var i = 0; i < word.length; i++)
        '${word[i]}+${shifts[i % shifts.length]}=${c[i]}',
    ];
    return answer(
      question:
          'Chiffre **$word** par Vigenère avec la clé **$key** '
          '(A = 0, la clé se répète).',
      answers: [c],
      explanation:
          'Décalages de la clé : ${shifts.join(', ')}. '
          '${steps.join(' ; ')} → **$c**.',
    );
  }
}

class ModuloGenerator extends _Crypto {
  const ModuloGenerator();

  @override
  String get id => 'gen-r309-modulo';
  @override
  String get notion => 'R3.09 · Arithmétique modulaire';

  @override
  Exercise generate(Random random) {
    final n = between(random, 5, 13);
    final a = between(random, -40, 120);
    final r = a % n;
    final q = (a - r) ~/ n;
    return answer(
      question: 'Calcule **$a mod $n** (reste entre 0 et ${n - 1}).',
      answers: ['$r'],
      explanation:
          '$a = $n × ${q < 0 ? '($q)' : '$q'} + $r, avec 0 ≤ $r < $n, donc '
          '$a ≡ **$r** (mod $n).'
          '${a < 0 ? ' Pour un négatif, on ajoute $n jusqu\'à tomber dans 0..${n - 1}.' : ''}',
    );
  }
}

class InverseModGenerator extends _Crypto {
  const InverseModGenerator();

  @override
  String get id => 'gen-r309-inverse';
  @override
  String get notion => 'R3.09 · Arithmétique modulaire';

  @override
  Exercise generate(Random random) {
    final n = pick(random, [7, 11, 13, 17, 26]);
    int a;
    do {
      a = between(random, 2, n - 1);
    } while (gcd(a, n) != 1);
    final d = inverseMod(a, n)!;
    return answer(
      question: 'Trouve l\'inverse de **$a modulo $n** (entre 1 et ${n - 1}).',
      answers: ['$d'],
      explanation:
          '$a × $d = ${a * d} = $n × ${a * d ~/ n} + 1, donc '
          '$a × $d ≡ 1 (mod $n) : l\'inverse est **$d**. Il existe car '
          'pgcd($a, $n) = 1.',
    );
  }
}

class AffineGenerator extends _Crypto {
  const AffineGenerator();

  @override
  String get id => 'gen-r309-affine';
  @override
  String get notion => 'R3.09 · Chiffrement affine';

  @override
  Exercise generate(Random random) {
    final a = pick(random, [3, 5, 7, 9, 11, 15, 17, 19, 21, 23, 25]);
    final b = between(random, 0, 25);
    final x = between(random, 0, 25);
    final y = (a * x + b) % 26;
    return answer(
      question:
          'Chiffre la lettre **${_alphabet[x]}** avec '
          'y = ($a·x + $b) mod 26 (A = 0, B = 1…).',
      answers: [_alphabet[y]],
      explanation:
          '${_alphabet[x]} = $x ; $a × $x + $b = ${a * x + b} ; '
          '${a * x + b} mod 26 = $y → **${_alphabet[y]}**.',
    );
  }
}

class RsaKeyGenerator extends _Crypto {
  const RsaKeyGenerator();

  @override
  String get id => 'gen-r309-rsa-d';
  @override
  String get notion => 'R3.09 · RSA';

  @override
  Exercise generate(Random random) {
    final (p, q) = pick(random, [
      (3, 11),
      (5, 11),
      (5, 7),
      (3, 7),
      (7, 11),
      (5, 13),
      (3, 17),
      (7, 13),
    ]);
    final phi = (p - 1) * (q - 1);
    int e;
    do {
      e = between(random, 3, 23);
    } while (gcd(e, phi) != 1);
    final d = inverseMod(e, phi)!;
    return answer(
      question: 'RSA avec p = $p, q = $q et e = $e. Calcule la clé privée d.',
      answers: ['$d'],
      explanation:
          'n = ${p * q}, φ(n) = ${p - 1} × ${q - 1} = $phi. '
          'd = e⁻¹ mod φ(n) : $e × $d = ${e * d} = $phi × ${e * d ~/ phi} + 1, '
          'donc **d = $d**.',
    );
  }
}

class RsaEncryptGenerator extends _Crypto {
  const RsaEncryptGenerator();

  @override
  String get id => 'gen-r309-rsa-chiffrer';
  @override
  String get notion => 'R3.09 · RSA';

  @override
  Exercise generate(Random random) {
    final n = pick(random, [33, 55, 85, 187]);
    final m = between(random, 2, 9);
    final c = powMod(m, 3, n);
    return answer(
      question: 'Clé publique (n = $n, e = 3). Chiffre le message m = $m.',
      answers: ['$c'],
      explanation: 'c = mᵉ mod n = $m³ mod $n = ${m * m * m} mod $n = **$c**.',
    );
  }
}

class DiffieHellmanGenerator extends _Crypto {
  const DiffieHellmanGenerator();

  @override
  String get id => 'gen-r309-diffie-hellman';
  @override
  String get notion => 'R3.09 · Symétrique, asymétrique et Diffie-Hellman';

  @override
  Exercise generate(Random random) {
    final p = pick(random, [11, 13, 17, 19, 23]);
    final g = between(random, 2, 6);
    final a = between(random, 2, 6);
    final b = between(random, 2, 6);
    final ga = powMod(g, a, p);
    final gb = powMod(g, b, p);
    final k = powMod(gb, a, p);
    return answer(
      question:
          'Diffie-Hellman : p = $p, g = $g. Alice choisit a = $a, Bob '
          'b = $b. Quelle clé commune obtiennent-ils ?',
      answers: ['$k'],
      explanation:
          'A = $g^$a mod $p = $ga ; B = $g^$b mod $p = $gb. '
          'Alice calcule B^a = $gb^$a mod $p = **$k**, Bob A^b = $ga^$b '
          'mod $p = $k : même clé, sans l\'avoir envoyée.',
    );
  }
}

class HammingDistanceGenerator extends _Crypto {
  const HammingDistanceGenerator();

  @override
  String get id => 'gen-r309-hamming';
  @override
  String get notion => 'R3.09 · Codes détecteurs et correcteurs';

  @override
  Exercise generate(Random random) {
    final x = random.nextInt(256);
    final y = x ^ (1 + random.nextInt(255));
    String bits(int v) => v.toRadixString(2).padLeft(8, '0');
    final xor = bits(x ^ y);
    final d = '1'.allMatches(xor).length;
    return answer(
      question: 'Distance de Hamming entre **${bits(x)}** et **${bits(y)}** ?',
      answers: ['$d'],
      explanation:
          'x ⊕ y = $xor ; son poids (nombre de 1) est **$d** : '
          'les mots diffèrent sur $d position${d > 1 ? 's' : ''}.',
    );
  }
}

class CodeCapacityGenerator extends _Crypto {
  const CodeCapacityGenerator();

  @override
  String get id => 'gen-r309-capacite';
  @override
  String get notion => 'R3.09 · Codes détecteurs et correcteurs';

  @override
  Exercise generate(Random random) {
    final d = between(random, 2, 9);
    final correct = random.nextBool();
    final value = correct ? (d - 1) ~/ 2 : d - 1;
    return answer(
      question:
          'Un code a une distance minimale d = $d. Combien d\'erreurs '
          'peut-il ${correct ? 'corriger' : 'détecter'} à coup sûr ?',
      answers: ['$value'],
      explanation:
          'Il détecte d − 1 = ${d - 1} erreurs et en corrige '
          '⌊(d − 1)/2⌋ = ${(d - 1) ~/ 2}. Réponse : **$value**.',
    );
  }
}

const cryptoGenerators = <ExerciseGenerator>[
  CaesarGenerator(),
  VigenereGenerator(),
  ModuloGenerator(),
  InverseModGenerator(),
  AffineGenerator(),
  RsaKeyGenerator(),
  RsaEncryptGenerator(),
  DiffieHellmanGenerator(),
  HammingDistanceGenerator(),
  CodeCapacityGenerator(),
];
