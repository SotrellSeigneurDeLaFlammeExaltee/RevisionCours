import 'package:material_ui/material_ui.dart';

import '../../../core/ui.dart';
import '../../content/domain/content_pack.dart';
import '../../content/domain/lesson.dart';
import '../domain/insights.dart';

/// The 20-minute plan before an exam: weakest sheets, then key questions.
class ExamEveScreen extends StatelessWidget {
  const ExamEveScreen({
    required this.subject,
    required this.eve,
    required this.onLesson,
    required this.onQuestions,
    super.key,
  });

  final Subject subject;
  final ExamEve eve;
  final ValueChanged<Lesson> onLesson;
  final VoidCallback onQuestions;

  @override
  Widget build(BuildContext context) {
    final color = Color(subject.color);
    return Scaffold(
      appBar: AppBar(title: Text('Veille d\'examen · ${subject.id}')),
      body: ListView(
        padding: Gaps.page,
        children: [
          const Text(
            '20 minutes pour arriver serein : relis l\'essentiel de tes '
            'fiches les plus fragiles, puis vérifie-toi sur les questions clés.',
          ),
          Gaps.section,
          SectionTitle(
            '1 · Relire l\'essentiel',
            subtitle: 'Tes fiches les moins maîtrisées · ≈ 10 min',
          ),
          if (eve.lessons.isEmpty)
            const Text('Pas de fiche pour cette matière.'),
          for (final lesson in eve.lessons)
            ActionCard(
              leading: IconBubble(
                color: color,
                size: 44,
                child: Icon(Icons.menu_book_outlined, color: color),
              ),
              title: lesson.title,
              subtitle: lesson.sections.map((s) => s.heading).join(' · '),
              onTap: () => onLesson(lesson),
            ),
          Gaps.section,
          SectionTitle(
            '2 · Questions clés',
            subtitle:
                '${eve.exercises.length} questions, tes erreurs d\'abord · '
                '≈ 10 min',
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: color),
            onPressed: eve.exercises.isEmpty ? null : onQuestions,
            icon: const Icon(Icons.bolt),
            label: const Text('Lancer les questions clés'),
          ),
          Gaps.section,
          const Text(
            '🌙 Ensuite, stop : une bonne nuit consolide mieux la mémoire '
            'qu\'une heure de plus.',
          ),
        ],
      ),
    );
  }
}
