import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/ui.dart';
import '../../cases/presentation/case_screen.dart';
import '../../content/domain/content_pack.dart';
import '../../content/domain/lesson.dart';
import '../../insights/domain/insights.dart';
import '../../insights/presentation/report_widgets.dart';
import 'lesson_screen.dart';

/// What to practise in a session: a whole subject or one lesson's notion.
typedef StartSession = Future<void> Function({
  String? subjectId,
  String? notion,
});

/// One subject in two tabs: its sheets, and every way to practise it.
class SubjectScreen extends ConsumerWidget {
  const SubjectScreen({
    required this.subject,
    required this.pack,
    required this.onStart,
    required this.onExam,
    required this.onEve,
    super.key,
  });

  final Subject subject;
  final ContentPack pack;
  final StartSession onStart;
  final VoidCallback onExam;
  final VoidCallback onEve;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(subject.color);
    final lessons = pack.lessonsOf(subject.id);
    return DefaultTabController(
      length: 2,
      initialIndex: lessons.isEmpty ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: color.withValues(alpha: 0.12),
          title: Row(
            children: [
              SubjectBadge(subject, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Text(subject.name, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          bottom: TabBar(
            indicatorColor: color,
            labelColor: color,
            tabs: const [
              Tab(text: 'Fiches'),
              Tab(text: 'S\'entraîner'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _SheetsTab(subject: subject, pack: pack, onStart: onStart),
            _TrainTab(
              subject: subject,
              pack: pack,
              onStart: onStart,
              onExam: onExam,
              onEve: onEve,
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetsTab extends ConsumerWidget {
  const _SheetsTab({
    required this.subject,
    required this.pack,
    required this.onStart,
  });

  final Subject subject;
  final ContentPack pack;
  final StartSession onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(subject.color);
    final lessons = pack.lessonsOf(subject.id);
    final now = ref.watch(clockProvider)();
    final cards = ref.watch(cardsProvider).value ?? const {};
    final mastery = Mastery();
    final overall = mastery.ofSubject(subject.id, pack.exercises, cards, now);
    return ListView(
      padding: Gaps.page,
      children: [
        Card(
          margin: EdgeInsets.zero,
          color: color.withValues(alpha: 0.10),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${subject.id} · ${plural(lessons.length, 'fiche')}',
                  style: TextStyle(color: color, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                MasteryBar(overall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (lessons.isEmpty)
          const Text(
            'Pas encore de fiche pour cette matière : entraîne-toi avec '
            'l\'onglet « S\'entraîner ».',
          )
        else ...[
          const SectionTitle(
            'Fiches de cours',
            subtitle: 'Lis la fiche, puis entraîne-toi juste dessus.',
          ),
          for (final (i, lesson) in lessons.indexed)
            _LessonTile(
              lesson: lesson,
              index: i + 1,
              color: color,
              questions: pack.exercises
                  .where((e) => e.notion == lesson.notion)
                  .length,
              mastery: mastery.ofNotion(
                lesson.notion,
                pack.exercises,
                cards,
                now,
              ),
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
    );
  }
}

class _TrainTab extends ConsumerWidget {
  const _TrainTab({
    required this.subject,
    required this.pack,
    required this.onStart,
    required this.onExam,
    required this.onEve,
  });

  final Subject subject;
  final ContentPack pack;
  final StartSession onStart;
  final VoidCallback onExam;
  final VoidCallback onEve;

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
    final count = pack.exercises.where((e) => e.subjectId == subject.id).length;
    final now = ref.watch(clockProvider)();
    final exams = ref.watch(examsProvider).value ?? const ExamCalendar();
    final days = exams.daysUntil(subject.id, now);
    final cases = pack.casesOf(subject.id);
    return ListView(
      padding: Gaps.page,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: color),
          onPressed: () => onStart(subjectId: subject.id),
          icon: const Icon(Icons.bolt),
          label: Text('Quiz de la matière · $count questions'),
        ),
        const SizedBox(height: 16),
        ActionCard(
          leading: IconBubble(
            color: color,
            size: 44,
            child: Icon(Icons.timer_outlined, color: color),
          ),
          title: 'Mini-contrôle chronométré · noté sur 20',
          subtitle:
              '${MockExam.questions} questions, '
              '${MockExam.perQuestion.inSeconds} s chacune, corrigé à la fin',
          onTap: onExam,
        ),
        ActionCard(
          leading: IconBubble(
            color: color,
            size: 44,
            child: const Text('🌙', style: TextStyle(fontSize: 22)),
          ),
          title: 'Veille d\'examen · 20 min',
          subtitle:
              'Tes ${ExamEve.sheets} fiches les plus fragiles, puis '
              '${ExamEve.questions} questions clés',
          onTap: onEve,
        ),
        for (final study in cases)
          ActionCard(
            leading: IconBubble(
              color: color,
              size: 44,
              child: const Text('🧩', style: TextStyle(fontSize: 22)),
            ),
            title: 'Cas pratique : ${study.title}',
            subtitle: '${plural(study.steps.length, 'étape')}, noté sur 20',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CaseScreen(study: study, color: color),
              ),
            ),
          ),
        Gaps.section,
        const SectionTitle('Date du contrôle'),
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: const Icon(Icons.event),
            title: Text(
              days == null
                  ? 'Date du contrôle : non définie'
                  : 'Contrôle ${days == 0 ? 'aujourd\'hui' : 'dans ${plural(days, 'jour')}'}',
            ),
            subtitle: const Text(
              'À 7 jours, tes sessions du jour se concentrent sur cette matière.',
            ),
            trailing: days == null
                ? const Icon(Icons.edit_calendar_outlined)
                : IconButton(
                    tooltip: 'Effacer la date',
                    icon: const Icon(Icons.close),
                    onPressed: () =>
                        ref.read(examsProvider.notifier).set(subject.id, null),
                  ),
            onTap: () => _pickExamDate(context, ref),
          ),
        ),
      ],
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
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color,
              child: Text(
                '$index',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    plural(questions, 'question'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  MasteryBar(mastery),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.menu_book_rounded, color: color),
          ],
        ),
      ),
    ),
  );
}
