import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../content/domain/content_pack.dart';
import '../../content/domain/exercise.dart';
import '../../insights/domain/insights.dart';
import '../../insights/presentation/exam_screen.dart';
import '../../review/domain/memory.dart';
import '../../session/presentation/session_screen.dart';

/// Starts every kind of practice: daily session, sheet, mistakes, mock exam.
class Launcher {
  Launcher(this._context, this._ref);

  final BuildContext _context;
  final WidgetRef _ref;
  final _random = Random();

  /// Generated exercises get new values every time they are played.
  List<Exercise> _fresh(List<Exercise> exercises) {
    final generators = _ref.read(generatorsProvider);
    return [for (final e in exercises) generators.refresh(e, _random)];
  }

  Future<void> session({String? subjectId, String? notion}) async {
    final pack = await _ref.read(contentPackProvider.future);
    final cards = await _ref.read(localStoreProvider).loadAll();
    final exams = await _ref.read(examsProvider.future);
    final now = _ref.read(clockProvider)();
    final planned = SessionPlanner(_random).plan(
      pool: pack.exercises,
      cards: cards,
      now: now,
      subjectId: subjectId,
      notion: notion,
      focusSubjectId: exams.focus(now)?.subjectId,
    );
    await _play(_fresh(planned));
  }

  Future<void> mistakes() async {
    final pack = await _ref.read(contentPackProvider.future);
    final book = await _ref.read(mistakesProvider.future);
    await _play(
      _fresh(book.exercises(pack.exercises, limit: SessionPlanner.defaultSize)),
    );
  }

  Future<void> exam(Subject subject) async {
    final pack = await _ref.read(contentPackProvider.future);
    final exercises = _fresh(
      MockExam.pick(pack.exercises, subject.id, _random),
    );
    if (exercises.isEmpty || !_context.mounted) return;
    await Navigator.of(_context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExamScreen(
          title: 'Mini-contrôle · ${subject.id}',
          exercises: exercises,
        ),
      ),
    );
  }

  Future<void> _play(List<Exercise> exercises) async {
    if (exercises.isEmpty || !_context.mounted) return;
    await Navigator.of(_context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionScreen(exercises: exercises),
      ),
    );
  }
}
