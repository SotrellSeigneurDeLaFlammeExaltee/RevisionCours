import 'dart:convert';

import '../domain/content_pack.dart';
import '../domain/exercise.dart';
import '../domain/lesson.dart';

/// Fields every exercise has, already validated.
typedef ExerciseBase = ({
  String id,
  String subjectId,
  String notion,
  String explanation,
  String? diagram,
  String? code,
});

typedef ExerciseFactory = Exercise Function(Json json, ExerciseBase base);
typedef Json = Map<String, dynamic>;

/// Maps the `type` field of a JSON exercise to its parser.
class ExerciseRegistry {
  ExerciseRegistry(this._factories);

  ExerciseRegistry.defaults()
    : this({
        'mcq': _parseMcq,
        'true_false': _parseTrueFalse,
        'order': _parseOrder,
      });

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
      code: base.code,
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
        code: base.code,
        statement: readText(json, 'statement'),
        answer: read<bool>(json, 'answer'),
      );

  static Exercise _parseOrder(Json json, ExerciseBase base) {
    final lines = read<List<dynamic>>(json, 'lines');
    if (lines.length < 3 || lines.length > 8) {
      throw FormatException('${base.id} : 3 à 8 lignes attendues');
    }
    return OrderExercise(
      id: base.id,
      subjectId: base.subjectId,
      notion: base.notion,
      explanation: base.explanation,
      diagram: base.diagram,
      code: base.code,
      prompt: readText(json, 'prompt'),
      lines: [for (final l in lines) _text(l, base.id)],
    );
  }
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
        diagram: _diagram(raw['diagram']),
        code: _optionalText(raw['code'], 'code', _maxCodeLength),
      );
      if (!subjectIds.contains(base.subjectId)) {
        throw FormatException('${base.id} : matière inconnue');
      }
      if (!ids.add(base.id)) throw FormatException('${base.id} : id en double');
      exercises.add(_registry.parse(raw, base));
    }
    final lessonIds = <String>{};
    final lessons = [
      for (final raw in (root['lessons'] ?? const []) as List<dynamic>)
        _lesson(raw, subjectIds),
    ];
    for (final l in lessons) {
      if (!lessonIds.add(l.id)) throw FormatException('${l.id} : id en double');
    }
    return ContentPack(
      version: readText(root, 'version'),
      subjects: subjects,
      exercises: exercises,
      lessons: lessons,
    );
  }

  Lesson _lesson(dynamic raw, Set<String> subjectIds) {
    if (raw is! Json) throw const FormatException('Fiche invalide');
    final id = readText(raw, 'id');
    final subjectId = readText(raw, 'subject');
    if (!subjectIds.contains(subjectId)) {
      throw FormatException('$id : matière inconnue');
    }
    final sections = read<List<dynamic>>(raw, 'sections');
    if (sections.isEmpty || sections.length > 12) {
      throw FormatException('$id : 1 à 12 sections attendues');
    }
    return Lesson(
      id: id,
      subjectId: subjectId,
      title: readText(raw, 'title'),
      notion: readText(raw, 'notion'),
      sections: [
        for (final s in sections)
          if (s is Json)
            LessonSection(
              heading: readText(s, 'heading'),
              text: _optionalText(s['text'], 'text', _maxLessonText) ?? '',
              code: _optionalText(s['code'], 'code', _maxCodeLength),
              diagram: _diagram(s['diagram']),
            )
          else
            throw FormatException('$id : section invalide'),
      ],
    );
  }

  String? _diagram(dynamic value) {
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

/// Upper bounds on texts, so a bad pack cannot flood the UI.
const _maxTextLength = 600;
const _maxCodeLength = 1500;
const _maxLessonText = 2500;

String? _optionalText(dynamic value, String context, int max) {
  if (value == null) return null;
  return _text(value, context, max: max);
}

T read<T>(Json json, String key) {
  final value = json[key];
  if (value is! T) throw FormatException('Champ « $key » manquant ou invalide');
  return value;
}

String readText(Json json, String key) => _text(json[key], key);

String _text(dynamic value, String context, {int max = _maxTextLength}) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Texte attendu : $context');
  }
  if (value.length > max) {
    throw FormatException('Texte trop long : $context');
  }
  return value;
}
