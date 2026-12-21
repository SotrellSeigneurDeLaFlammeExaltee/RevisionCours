import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../content/domain/exercise.dart';
import 'lesson_screen.dart';

/// Opens the sheet teaching the notion of [exercise], without leaving the
/// session. Hidden if the pack has no such sheet.
class ReviewSheetButton extends ConsumerWidget {
  const ReviewSheetButton(this.exercise, {super.key});

  final Exercise exercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pack = ref.watch(contentPackProvider).value;
    final lesson = pack?.lessonOf(exercise);
    if (lesson == null) return const SizedBox.shrink();
    final color = pack?.subject(lesson.subjectId)?.color ?? 0xFFFF7A1A;
    return TextButton.icon(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LessonScreen(lesson: lesson, color: Color(color)),
        ),
      ),
      icon: const Icon(Icons.menu_book_outlined),
      label: const Text('Revoir la fiche'),
    );
  }
}
