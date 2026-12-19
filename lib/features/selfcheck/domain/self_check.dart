import '../../content/domain/exercise.dart';

/// Something to write (a Gherkin scenario, a user story, a class), then
/// compare with a model answer and grade oneself with a checklist.
///
/// Free writing cannot be checked by the app: the [criteria] make the
/// self-grading honest and precise. Right only if every criterion holds.
class SelfCheckExercise extends Exercise {
  const SelfCheckExercise({
    required super.id,
    required super.subjectId,
    required super.notion,
    required super.explanation,
    super.diagram,
    super.code,
    required this.prompt,
    required this.model,
    required this.criteria,
  });

  /// Shortest draft before the model answer can be shown.
  static const minDraft = 10;

  final String prompt;

  /// One model answer among others possible.
  final String model;

  /// What a good answer must contain, 2 to 6 items.
  final List<String> criteria;

  @override
  String get text => prompt;

  bool isCorrect(Set<int> ticked) =>
      ticked.length == criteria.length &&
      ticked.every((i) => i >= 0 && i < criteria.length);
}
