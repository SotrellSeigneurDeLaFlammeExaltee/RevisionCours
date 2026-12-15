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
