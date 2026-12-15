import 'package:material_ui/material_ui.dart';

import '../../content/domain/content_pack.dart';
import '../../content/domain/lesson.dart';
import 'lesson_screen.dart';

/// What to practise in a session: a whole subject or one lesson's notion.
typedef StartSession = Future<void> Function({
  String? subjectId,
  String? notion,
});

/// One subject: its quiz, then its course sheets.
class SubjectScreen extends StatelessWidget {
  const SubjectScreen({
    required this.subject,
    required this.pack,
    required this.onStart,
    super.key,
  });

  final Subject subject;
  final ContentPack pack;
  final StartSession onStart;

  @override
  Widget build(BuildContext context) {
    final color = Color(subject.color);
    final lessons = pack.lessonsOf(subject.id);
    final count = pack.exercises.where((e) => e.subjectId == subject.id).length;
    return Scaffold(
      appBar: AppBar(title: Text(subject.name)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: color),
            onPressed: () => onStart(subjectId: subject.id),
            icon: const Icon(Icons.bolt),
            label: Text('Quiz de la matière · $count questions'),
          ),
          if (lessons.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text(
              'Fiches de cours',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            const Text('Lis la fiche, puis entraîne-toi juste dessus.'),
            const SizedBox(height: 12),
            for (final (i, lesson) in lessons.indexed)
              _LessonTile(
                lesson: lesson,
                index: i + 1,
                color: color,
                questions: pack.exercises
                    .where((e) => e.notion == lesson.notion)
                    .length,
                onOpen: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LessonScreen(
                      lesson: lesson,
                      color: color,
                      onPractice: () =>
                          onStart(subjectId: subject.id, notion: lesson.notion),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.index,
    required this.color,
    required this.questions,
    required this.onOpen,
  });

  final Lesson lesson;
  final int index;
  final Color color;
  final int questions;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: color.withValues(alpha: 0.6), width: 2),
    ),
    child: ListTile(
      onTap: onOpen,
      leading: CircleAvatar(
        backgroundColor: color,
        child: Text(
          '$index',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      title: Text(
        lesson.title,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      subtitle: Text('$questions questions'),
      trailing: const Icon(Icons.menu_book_rounded),
    ),
  );
}
