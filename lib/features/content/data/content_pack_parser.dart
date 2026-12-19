import 'dart:convert';

import '../domain/case_study.dart';
import '../domain/content_pack.dart';
import '../domain/exercise.dart';
import '../domain/lesson.dart';
import '../../selfcheck/domain/self_check.dart';
import '../../sql/domain/sql.dart';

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
        'fill_blank': _parseFillBlank,
        'find_bug': _parseFindBug,
        'short_answer': _parseShortAnswer,
        'match': _parseMatch,
        'sql_query': _parseSqlQuery,
        'self_check': _parseSelfCheck,
      });

  final Map<String, ExerciseFactory> _factories;

  bool knows(Object? type) => _factories.containsKey(type);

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

  static Exercise _parseFillBlank(Json json, ExerciseBase base) {
    final template = _text(json['template'], base.id, max: _maxCodeLength);
    final blanks = FillBlankExercise.blankMarker.allMatches(template).length;
    final answers = _texts(json, 'answers', base.id, 1, 6);
    if (blanks != answers.length) {
      throw FormatException('${base.id} : autant de réponses que de trous');
    }
    final distractors = json['distractors'] == null
        ? const <String>[]
        : _texts(json, 'distractors', base.id, 0, 6);
    return FillBlankExercise(
      id: base.id,
      subjectId: base.subjectId,
      notion: base.notion,
      explanation: base.explanation,
      diagram: base.diagram,
      code: base.code,
      prompt: readText(json, 'prompt'),
      template: template,
      answers: answers,
      distractors: distractors,
    );
  }

  static Exercise _parseFindBug(Json json, ExerciseBase base) {
    final lines = _texts(json, 'lines', base.id, 3, 15);
    final bug = read<int>(json, 'bug');
    if (bug < 0 || bug >= lines.length) {
      throw FormatException('${base.id} : ligne fautive hors du code');
    }
    return FindBugExercise(
      id: base.id,
      subjectId: base.subjectId,
      notion: base.notion,
      explanation: base.explanation,
      diagram: base.diagram,
      code: base.code,
      prompt: readText(json, 'prompt'),
      lines: lines,
      bugIndex: bug,
    );
  }

  static Exercise _parseShortAnswer(Json json, ExerciseBase base) {
    final tolerance = json['tolerance'];
    if (tolerance != null && (tolerance is! num || tolerance < 0)) {
      throw FormatException('${base.id} : tolérance invalide');
    }
    return ShortAnswerExercise(
      id: base.id,
      subjectId: base.subjectId,
      notion: base.notion,
      explanation: base.explanation,
      diagram: base.diagram,
      code: base.code,
      question: readText(json, 'question'),
      answers: _texts(json, 'answers', base.id, 1, 8),
      tolerance: (tolerance as num?)?.toDouble(),
    );
  }

  static Exercise _parseMatch(Json json, ExerciseBase base) {
    final raw = read<List<dynamic>>(json, 'pairs');
    if (raw.length < 3 || raw.length > 6) {
      throw FormatException('${base.id} : 3 à 6 paires attendues');
    }
    final pairs = [
      for (final p in raw)
        if (p is List && p.length == 2)
          (_text(p[0], base.id), _text(p[1], base.id))
        else
          throw FormatException('${base.id} : paire invalide'),
    ];
    return MatchExercise(
      id: base.id,
      subjectId: base.subjectId,
      notion: base.notion,
      explanation: base.explanation,
      diagram: base.diagram,
      code: base.code,
      prompt: readText(json, 'prompt'),
      pairs: pairs,
    );
  }

  static Exercise _parseSqlQuery(Json json, ExerciseBase base) {
    final ordered = json['ordered'] ?? false;
    if (ordered is! bool) {
      throw FormatException('${base.id} : ordered invalide');
    }
    final expected = _text(json['expected'], base.id, max: SqlGuard.maxLength);
    if (SqlGuard.check(expected) case final why?) {
      throw FormatException('${base.id} : $why');
    }
    return SqlQueryExercise(
      id: base.id,
      subjectId: base.subjectId,
      notion: base.notion,
      explanation: base.explanation,
      diagram: base.diagram,
      code: base.code,
      question: readText(json, 'question'),
      setup: _text(json['setup'], base.id, max: maxDatabaseLength),
      expected: expected,
      ordered: ordered,
    );
  }

  static Exercise _parseSelfCheck(Json json, ExerciseBase base) =>
      SelfCheckExercise(
        id: base.id,
        subjectId: base.subjectId,
        notion: base.notion,
        explanation: base.explanation,
        diagram: base.diagram,
        code: base.code,
        prompt: readText(json, 'prompt'),
        model: _text(json['model'], base.id, max: _maxCodeLength),
        criteria: _texts(json, 'criteria', base.id, 2, 6),
      );

  static List<String> _texts(
    Json json,
    String key,
    String id,
    int min,
    int max,
  ) {
    final list = read<List<dynamic>>(json, key);
    if (list.length < min || list.length > max) {
      throw FormatException('$id : $min à $max éléments dans « $key »');
    }
    return [for (final v in list) _text(v, id)];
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
    final databases = _databases(root);
    final ids = <String>{};
    final exercises = <Exercise>[];
    final skipped = <String>{};
    for (final raw in read<List<dynamic>>(root, 'exercises')) {
      if (raw is! Json) throw const FormatException('Exercice invalide');
      // A newer pack may bring kinds of exercise this version cannot play:
      // they are skipped, the rest of the pack stays usable.
      if (!_registry.knows(read<String>(raw, 'type'))) {
        skipped.add(readText(raw, 'id'));
        continue;
      }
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
      exercises.add(_registry.parse(_withDatabase(raw, databases), base));
    }
    final lessonIds = <String>{};
    final lessons = [
      for (final raw in _list(root, 'lessons')) _lesson(raw, subjectIds),
    ];
    for (final l in lessons) {
      if (!lessonIds.add(l.id)) throw FormatException('${l.id} : id en double');
    }
    final byId = {for (final e in exercises) e.id: e};
    final caseIds = <String>{};
    final cases = <CaseStudy>[];
    for (final raw in _list(root, 'cases')) {
      final study = _case(raw, subjectIds, byId, skipped);
      if (!caseIds.add(study.id)) {
        throw FormatException('${study.id} : id en double');
      }
      if (study.steps.isNotEmpty) cases.add(study);
    }
    return ContentPack(
      version: readText(root, 'version'),
      subjects: subjects,
      exercises: exercises,
      lessons: lessons,
      cases: cases,
    );
  }

  /// Practice databases (SQL creating and filling tables), by id.
  Map<String, String> _databases(Json root) {
    final list = _list(root, 'databases');
    if (list.length > 10) throw const FormatException('Trop de bases');
    final databases = <String, String>{};
    for (final raw in list) {
      if (raw is! Json) throw const FormatException('Base invalide');
      databases[readText(raw, 'id')] = _text(
        raw['sql'],
        'sql',
        max: maxDatabaseLength,
      );
    }
    return databases;
  }

  /// An exercise naming a `database` receives its SQL as `setup`.
  Json _withDatabase(Json raw, Map<String, String> databases) {
    final name = raw['database'];
    if (name == null) return raw;
    final sql = databases[name];
    if (sql == null) throw FormatException('Base inconnue : $name');
    return {...raw, 'setup': sql};
  }

  /// An optional list of the pack: absent means empty.
  List<dynamic> _list(Json root, String key) {
    final value = root[key] ?? const <dynamic>[];
    if (value is! List<dynamic>) {
      throw FormatException('Liste attendue : $key');
    }
    return value;
  }

  /// A case refers to exercises of the pack, of its own subject. Steps whose
  /// exercise this version cannot play are left out.
  CaseStudy _case(
    dynamic raw,
    Set<String> subjectIds,
    Map<String, Exercise> exercises,
    Set<String> skipped,
  ) {
    if (raw is! Json) throw const FormatException('Cas pratique invalide');
    final id = readText(raw, 'id');
    final subjectId = readText(raw, 'subject');
    if (!subjectIds.contains(subjectId)) {
      throw FormatException('$id : matière inconnue');
    }
    final rawSteps = read<List<dynamic>>(raw, 'steps');
    if (rawSteps.length < 3 || rawSteps.length > 12) {
      throw FormatException('$id : 3 à 12 étapes attendues');
    }
    final steps = <CaseStep>[];
    for (final s in rawSteps) {
      if (s is! Json) throw FormatException('$id : étape invalide');
      final ref = readText(s, 'exercise');
      if (skipped.contains(ref)) continue;
      final exercise = exercises[ref];
      if (exercise == null || exercise.subjectId != subjectId) {
        throw FormatException('$id : exercice inconnu $ref');
      }
      steps.add(CaseStep(brief: readText(s, 'brief'), exercise: exercise));
    }
    return CaseStudy(
      id: id,
      subjectId: subjectId,
      title: readText(raw, 'title'),
      context: _text(raw['context'], 'context', max: _maxLessonText),
      steps: steps,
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
      icon: _optionalText(raw['icon'], 'icon', 12) ?? '📘',
    );
  }
}

/// Upper bounds on texts, so a bad pack cannot flood the UI.
const _maxTextLength = 600;
const _maxCodeLength = 1500;
const _maxLessonText = 2500;

/// Upper bound on the SQL of a practice database.
const maxDatabaseLength = 30000;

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
