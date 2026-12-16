import 'exercise.dart';

/// A practical case: one fictional project, followed step by step.
///
/// Each step tells what happens in the project, then asks an exercise of
/// the pack, so the answer also counts for spaced repetition and mistakes.
class CaseStudy {
  const CaseStudy({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.context,
    required this.steps,
  });

  final String id;
  final String subjectId;
  final String title;

  /// The situation, read before the first step.
  final String context;
  final List<CaseStep> steps;

  List<Exercise> get exercises => [for (final s in steps) s.exercise];
}

class CaseStep {
  const CaseStep({required this.brief, required this.exercise});

  /// What happens in the project at this step.
  final String brief;
  final Exercise exercise;
}
