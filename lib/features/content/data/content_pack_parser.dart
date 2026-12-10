import 'dart:convert';

import '../domain/content_pack.dart';
import '../domain/exercise.dart';

/// Fields every exercise has, already validated.
typedef ExerciseBase = ({
  String id,
  String subjectId,
  String notion,
  String explanation,
  String? diagram,
});

typedef ExerciseFactory = Exercise Function(Json json, ExerciseBase base);
typedef Json = Map<String, dynamic>;

/// Maps the `type` field of a JSON exercise to its parser.
class ExerciseRegistry {
  ExerciseRegistry(this._factories);

  ExerciseRegistry.defaults()
    : this({'mcq': _parseMcq, 'true_false': _parseTrueFalse});

  final Map<String, ExerciseFactory> _factories;

  Exercise parse(Json json, ExerciseBase base) {
    final type = read<String>(json, 'type');
    final factory = _factories[type];
    if (factory == null) {
      throw FormatException('Type d\'exercice inconnu : $type');
    }
    return factory(json, base);
  }

  static Exercise _parseMcq(Json json, ExerciseBase base) {
    final choices = read<List<dynamic>>(json, 'choices');
    if (choices.length < 2 || choices.length > 6) {
      throw FormatException('${base.id} : 2 à 6 choix attendus');
    }
    final answer = read<int>(json, 'answer');
    if (answer < 0 || answer >= choices.length) {
      throw FormatException('${base.id} : réponse hors des choix');
    }
    return McqExercise(
      id: base.id,
      subjectId: base.subjectId,
      notion: base.notion,
      explanation: base.explanation,
      diagram: base.diagram,
      question: readText(json, 'question'),
      choices: [for (final c in choices) _text(c, base.id)],
      answerIndex: answer,
    );
  }

  static Exercise _parseTrueFalse(Json json, ExerciseBase base) =>
      TrueFalseExercise(
        id: base.id,
        subjectId: base.subjectId,
        notion: base.notion,
        explanation: base.explanation,
        diagram: base.diagram,
        statement: readText(json, 'statement'),
        answer: read<bool>(json, 'answer'),
      );
}

/// Turns untrusted JSON into a [ContentPack], or throws [FormatException].
class ContentPackParser {
  ContentPackParser(this._registry);

  static const supportedSchema = 1;

  final ExerciseRegistry _registry;

  ContentPack parse(String source) {
    final root = jsonDecode(source);
    if (root is! Json) throw const FormatException('Objet JSON attendu');
    if (read<int>(root, 'schemaVersion') != supportedSchema) {
      throw const FormatException('Version de schéma non prise en charge');
    }
    final subjects = [
      for (final s in read<List<dynamic>>(root, 'subjects')) _subject(s),
    ];
    final subjectIds = {for (final s in subjects) s.id};
    final ids = <String>{};
    final exercises = <Exercise>[];
    for (final raw in read<List<dynamic>>(root, 'exercises')) {
      if (raw is! Json) throw const FormatException('Exercice invalide');
      final base = (
        id: readText(raw, 'id'),
        subjectId: readText(raw, 'subject'),
        notion: readText(raw, 'notion'),
        explanation: readText(raw, 'explanation'),
        diagram: _diagram(raw),
      );
      if (!subjectIds.contains(base.subjectId)) {
        throw FormatException('${base.id} : matière inconnue');
      }
      if (!ids.add(base.id)) throw FormatException('${base.id} : id en double');
      exercises.add(_registry.parse(raw, base));
    }
    return ContentPack(
      version: readText(root, 'version'),
      subjects: subjects,
      exercises: exercises,
    );
  }

  String? _diagram(Json raw) {
    final value = raw['diagram'];
    if (value == null) return null;
    if (value is! String || !RegExp(r'^[a-z0-9_]{1,40}$').hasMatch(value)) {
      throw const FormatException('Schéma invalide');
    }
    return value;
  }

  Subject _subject(dynamic raw) {
    if (raw is! Json) throw const FormatException('Matière invalide');
    final hex = readText(raw, 'color');
    if (!RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)) {
      throw FormatException('Couleur invalide : $hex');
    }
    return Subject(
      id: readText(raw, 'id'),
      name: readText(raw, 'name'),
      color: 0xFF000000 | int.parse(hex.substring(1), radix: 16),
    );
  }
}

/// Upper bound on any text, so a bad pack cannot flood the UI.
const _maxTextLength = 600;

T read<T>(Json json, String key) {
  final value = json[key];
  if (value is! T) throw FormatException('Champ « $key » manquant ou invalide');
  return value;
}

String readText(Json json, String key) => _text(json[key], key);

String _text(dynamic value, String context) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Texte attendu : $context');
  }
  if (value.length > _maxTextLength) {
    throw FormatException('Texte trop long : $context');
  }
  return value;
}
