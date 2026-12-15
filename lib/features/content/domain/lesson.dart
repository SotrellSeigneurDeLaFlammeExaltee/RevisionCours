/// A short course sheet, read before practising.
///
/// Texts are written for the app (reformulated), never copied from a course.
class Lesson {
  const Lesson({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.notion,
    required this.sections,
  });

  final String id;
  final String subjectId;
  final String title;

  /// Exercises whose `notion` equals this value train this lesson.
  final String notion;
  final List<LessonSection> sections;
}

class LessonSection {
  const LessonSection({
    required this.heading,
    required this.text,
    this.code,
    this.diagram,
  });

  final String heading;

  /// Paragraphs separated by blank lines. `**bold**` and `` `code` `` are
  /// the only inline marks.
  final String text;
  final String? code;
  final String? diagram;
}
