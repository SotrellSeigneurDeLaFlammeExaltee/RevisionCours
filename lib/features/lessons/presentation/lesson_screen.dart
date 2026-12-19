import 'package:material_ui/material_ui.dart';

import '../../content/domain/lesson.dart';
import '../../content/presentation/content_widgets.dart';
import '../../diagrams/presentation/diagrams.dart';

/// A course sheet, section after section, ending on a call to practise.
class LessonScreen extends StatelessWidget {
  const LessonScreen({
    required this.lesson,
    required this.color,
    this.onPractice,
    super.key,
  });

  final Lesson lesson;
  final Color color;

  /// Null hides the practice button (sheet opened during a session).
  final VoidCallback? onPractice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          for (final section in lesson.sections) ...[
            const SizedBox(height: 16),
            Text(
              section.heading,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            if (DiagramRegistry.defaults.knows(section.diagram)) ...[
              DiagramRegistry.defaults.build(context, section.diagram),
              const SizedBox(height: 10),
            ],
            for (final paragraph in section.text.split('\n\n'))
              if (paragraph.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MarkedText(paragraph.trim()),
                ),
            if (section.code != null) ...[
              CodeBlock(section.code!),
              const SizedBox(height: 6),
            ],
          ],
          if (onPractice != null) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: color),
              onPressed: onPractice,
              icon: const Icon(Icons.bolt),
              label: const Text('M\'entraîner sur cette fiche'),
            ),
          ],
        ],
      ),
    );
  }
}
