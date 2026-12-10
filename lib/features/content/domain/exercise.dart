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
  });

  final String id;
  final String subjectId;

  /// The course notion the exercise trains, e.g. "Patron Décorateur".
  final String notion;

  /// One sentence shown after the answer, right or wrong.
  final String explanation;
}

/// Multiple choice question with exactly one right answer.
class McqExercise extends Exercise {
  const McqExercise({
    required super.id,
    required super.subjectId,
    required super.notion,
    required super.explanation,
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
    required this.statement,
    required this.answer,
  });

  final String statement;
  final bool answer;

  bool isCorrect(bool value) => value == answer;
}
