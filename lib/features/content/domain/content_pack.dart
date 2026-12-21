import 'case_study.dart';
import 'exercise.dart';
import 'lesson.dart';

/// A course subject, e.g. "R3.04 – Qualité de développement".
class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.color,
    this.icon = '📘',
  });

  final String id;
  final String name;

  /// An emoji shown on the subject's cards.
  final String icon;

  /// ARGB color, so new subjects need no code change.
  final int color;
}

/// The set of subjects and exercises the app can play.
class ContentPack {
  const ContentPack({
    required this.version,
    required this.subjects,
    required this.exercises,
    this.lessons = const [],
    this.cases = const [],
  });

  final String version;
  final List<Subject> subjects;
  final List<Exercise> exercises;
  final List<Lesson> lessons;
  final List<CaseStudy> cases;

  /// The same pack with [extra] exercises appended.
  ContentPack withExercises(List<Exercise> extra) => ContentPack(
    version: version,
    subjects: subjects,
    exercises: [...exercises, ...extra],
    lessons: lessons,
    cases: cases,
  );

  List<Lesson> lessonsOf(String subjectId) => [
    for (final l in lessons)
      if (l.subjectId == subjectId) l,
  ];

  /// The sheet teaching the notion of [exercise], if there is one.
  Lesson? lessonOf(Exercise exercise) {
    for (final l in lessons) {
      if (l.notion == exercise.notion) return l;
    }
    return null;
  }

  List<CaseStudy> casesOf(String subjectId) => [
    for (final c in cases)
      if (c.subjectId == subjectId) c,
  ];

  Subject? subject(String id) {
    for (final s in subjects) {
      if (s.id == id) return s;
    }
    return null;
  }
}
