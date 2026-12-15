import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../insights/domain/insights.dart';
import '../../insights/presentation/report_widgets.dart';

import '../../content/domain/content_pack.dart';
import '../../content/domain/lesson.dart';
import 'lesson_screen.dart';

/// What to practise in a session: a whole subject or one lesson's notion.
typedef StartSession = Future<void> Function({
  String? subjectId,
  String? notion,
});

/// One subject: its quiz, its mock exam and exam date, then its sheets
/// with how well each one is known.
class SubjectScreen extends ConsumerWidget {
  const SubjectScreen({
    required this.subject,
    required this.pack,
    required this.onStart,
    required this.onExam,
    super.key,
  });

  final Subject subject;
  final ContentPack pack;
  final StartSession onStart;
  final VoidCallback onExam;

  Future<void> _pickExamDate(BuildContext context, WidgetRef ref) async {
    final now = ref.read(clockProvider)();
    final current = ref.read(examsProvider).value?.dates[subject.id];
    final day = await showDatePicker(
      context: context,
      initialDate: current != null && !current.isBefore(now) ? current : now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Date du contrôle',
    );
    if (day != null) {
      await ref.read(examsProvider.notifier).set(subject.id, day);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(subject.color);
    final lessons = pack.lessonsOf(subject.id);
    final count = pack.exercises.where((e) => e.subjectId == subject.id).length;
    final now = ref.watch(clockProvider)();
    final cards = ref.watch(cardsProvider).value ?? const {};
    final exams = ref.watch(examsProvider).value ?? const ExamCalendar();
    final days = exams.daysUntil(subject.id, now);
    final mastery = Mastery();
    double masteryOf(String notion) =>
        mastery.ofNotion(notion, pack.exercises, cards, now);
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
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onExam,
            icon: const Icon(Icons.timer_outlined),
            label: const Text('Mini-contrôle chronométré · noté sur 20'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(
              days == null
                  ? 'Date du contrôle : non définie'
                  : 'Contrôle ${days == 0 ? 'aujourd\'hui' : 'dans $days jour${days > 1 ? 's' : ''}'}',
            ),
            subtitle: const Text(
              'À 7 jours, tes sessions du jour se concentrent sur cette matière.',
            ),
            trailing: days == null
                ? null
                : IconButton(
                    tooltip: 'Effacer la date',
                    icon: const Icon(Icons.close),
                    onPressed: () =>
                        ref.read(examsProvider.notifier).set(subject.id, null),
                  ),
            onTap: () => _pickExamDate(context, ref),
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
                mastery: masteryOf(lesson.notion),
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
    required this.mastery,
    required this.onOpen,
  });

  final Lesson lesson;
  final int index;
  final Color color;
  final int questions;
  final double mastery;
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
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$questions questions'),
          const SizedBox(height: 4),
          MasteryBar(mastery),
        ],
      ),
      trailing: const Icon(Icons.menu_book_rounded),
    ),
  );
}
