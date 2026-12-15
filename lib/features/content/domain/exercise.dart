/// Data shared by every kind of exercise.
///
/// A new kind of exercise is a new subclass, registered in an
/// `ExerciseRegistry` (parsing) and an `ExerciseViewRegistry` (display):
/// existing code never changes (open/closed principle).
abstract class Exercise {
  const Exercise({
    required this.id,
    required this.subjectId,
    required this.notion,
    required this.explanation,
    this.diagram,
    this.code,
  });

  final String id;
  final String subjectId;

  /// The course notion the exercise trains, e.g. "Patron Décorateur".
  final String notion;

  /// One sentence shown after the answer, right or wrong.
  final String explanation;

  /// Optional id of a course diagram drawn above the question, e.g.
  /// "scrum_cycle". An id the app does not know is simply not drawn.
  final String? diagram;

  /// Optional code snippet shown under the question, in a monospace font.
  final String? code;

  /// The question as shown to the user, for summaries and corrections.
  String get text;
}

/// Multiple choice question with exactly one right answer.
class McqExercise extends Exercise {
  const McqExercise({
    required super.id,
    required super.subjectId,
    required super.notion,
    required super.explanation,
    super.diagram,
    super.code,
    required this.question,
    required this.choices,
    required this.answerIndex,
  });

  final String question;

  @override
  String get text => question;
  final List<String> choices;
  final int answerIndex;

  bool isCorrect(int choiceIndex) => choiceIndex == answerIndex;
}

/// A statement to judge as true or false.
class TrueFalseExercise extends Exercise {
  const TrueFalseExercise({
    required super.id,
    required super.subjectId,
    required super.notion,
    required super.explanation,
    super.diagram,
    super.code,
    required this.statement,
    required this.answer,
  });

  final String statement;

  @override
  String get text => statement;
  final bool answer;

  bool isCorrect(bool value) => value == answer;
}

/// Lines of code or steps to put back in the right order.
///
/// [lines] holds the expected order; the view shuffles them.
class OrderExercise extends Exercise {
  const OrderExercise({
    required super.id,
    required super.subjectId,
    required super.notion,
    required super.explanation,
    super.diagram,
    super.code,
    required this.prompt,
    required this.lines,
  });

  final String prompt;

  @override
  String get text => prompt;
  final List<String> lines;

  /// Compares texts, so two identical lines (e.g. `}`) are interchangeable.
  bool isCorrect(List<String> answer) {
    if (answer.length != lines.length) return false;
    for (var i = 0; i < lines.length; i++) {
      if (answer[i] != lines[i]) return false;
    }
    return true;
  }
}

/// Code (or text) with blanks to fill from a bank of words.
///
/// Each [blankMarker] in [template] is a blank; [answers] holds the right
/// word for each, in order. [distractors] are extra wrong words in the bank.
class FillBlankExercise extends Exercise {
  const FillBlankExercise({
    required super.id,
    required super.subjectId,
    required super.notion,
    required super.explanation,
    super.diagram,
    super.code,
    required this.prompt,
    required this.template,
    required this.answers,
    this.distractors = const [],
  });

  static const blankMarker = '___';

  final String prompt;

  @override
  String get text => prompt;
  final String template;
  final List<String> answers;
  final List<String> distractors;

  /// The template split around its blanks: one more part than blanks.
  List<String> get parts => template.split(blankMarker);

  /// The template with [words] in the blanks (missing ones stay blank).
  String fill(List<String?> words) {
    final p = parts;
    final out = StringBuffer(p.first);
    for (var i = 1; i < p.length; i++) {
      final w = i - 1 < words.length ? words[i - 1] : null;
      out
        ..write(w ?? blankMarker)
        ..write(p[i]);
    }
    return out.toString();
  }

  bool isCorrect(List<String> filled) => _sameList(filled, answers);
}

/// Lines of code where exactly one is wrong: tap it.
class FindBugExercise extends Exercise {
  const FindBugExercise({
    required super.id,
    required super.subjectId,
    required super.notion,
    required super.explanation,
    super.diagram,
    super.code,
    required this.prompt,
    required this.lines,
    required this.bugIndex,
  });

  final String prompt;

  @override
  String get text => prompt;
  final List<String> lines;
  final int bugIndex;

  bool isCorrect(int lineIndex) => lineIndex == bugIndex;
}

/// A short answer to type: a word, a value, an output.
///
/// Comparison ignores case, extra spaces and the decimal separator. With a
/// [tolerance], the answer is a number and close values are accepted.
class ShortAnswerExercise extends Exercise {
  const ShortAnswerExercise({
    required super.id,
    required super.subjectId,
    required super.notion,
    required super.explanation,
    super.diagram,
    super.code,
    required this.question,
    required this.answers,
    this.tolerance,
  });

  final String question;

  @override
  String get text => question;

  /// Accepted answers; the first one is shown as the solution.
  final List<String> answers;
  final double? tolerance;

  bool isCorrect(String input) {
    final given = normalize(input);
    if (given.isEmpty) return false;
    final tol = tolerance;
    if (tol != null) {
      final value = double.tryParse(given);
      final expected = double.tryParse(normalize(answers.first));
      if (value != null && expected != null) {
        return (value - expected).abs() <= tol + 1e-9;
      }
    }
    return answers.any((a) => normalize(a) == given);
  }

  /// Lower case, single spaces, decimal comma read as a point,
  /// commas and semicolons between items read as spaces.
  static String normalize(String s) {
    var out = s.trim().toLowerCase();
    out = out.replaceAllMapped(RegExp(r'(\d),(\d)'), (m) => '${m[1]}.${m[2]}');
    out = out.replaceAll(RegExp(r';|,(\s|$)'), ' ');
    return out.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

/// Pairs to match: each left item goes with one right item.
class MatchExercise extends Exercise {
  const MatchExercise({
    required super.id,
    required super.subjectId,
    required super.notion,
    required super.explanation,
    super.diagram,
    super.code,
    required this.prompt,
    required this.pairs,
  });

  final String prompt;

  @override
  String get text => prompt;
  final List<(String, String)> pairs;

  /// Compares texts, so two identical right items are interchangeable.
  bool matches(int left, int right) => pairs[left].$2 == pairs[right].$2;
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
