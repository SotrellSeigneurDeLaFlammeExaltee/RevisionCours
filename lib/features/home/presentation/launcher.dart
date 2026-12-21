import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../cases/presentation/case_screen.dart';
import '../../content/domain/case_study.dart';
import '../../content/domain/content_pack.dart';
import '../../content/domain/exercise.dart';
import '../../insights/domain/insights.dart';
import '../../insights/presentation/exam_eve_screen.dart';
import '../../insights/presentation/exam_screen.dart';
import '../../lessons/presentation/lesson_screen.dart';
import '../../content/domain/lesson.dart';
import '../../review/domain/memory.dart';
import '../../session/domain/paused_session.dart';
import '../../session/domain/session.dart';
import '../../session/presentation/result_screen.dart';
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

  /// The 20-minute plan for the eve of an exam.
  Future<void> examEve(Subject subject) async {
    final pack = await _ref.read(contentPackProvider.future);
    final eve = ExamEve.plan(
      subjectId: subject.id,
      pool: pack.exercises,
      lessons: pack.lessons,
      cards: await _ref.read(localStoreProvider).loadAll(),
      mistakes: await _ref.read(mistakesProvider.future),
      now: _ref.read(clockProvider)(),
      random: _random,
    );
    if (!_context.mounted) return;
    await Navigator.of(_context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExamEveScreen(
          subject: subject,
          eve: eve,
          onLesson: (l) => lesson(l, subject),
          onQuestions: () => _play(_fresh(eve.exercises)),
        ),
      ),
    );
  }

  /// Generated calculations only, with new values every time.
  Future<void> drill() async {
    final pack = await _ref.read(contentPackProvider.future);
    final subjects = {for (final s in pack.subjects) s.id};
    final exercises = _ref.read(generatorsProvider).sample(_random, subjects)
      ..shuffle(_random);
    await _play(exercises.take(SessionPlanner.defaultSize).toList());
  }

  Future<void> caseStudy(CaseStudy study) async {
    final pack = await _ref.read(contentPackProvider.future);
    final color = Color(pack.subject(study.subjectId)?.color ?? 0xFFFF7A1A);
    if (!_context.mounted) return;
    await Navigator.of(_context).push(
      MaterialPageRoute<void>(
        builder: (_) => CaseScreen(study: study, color: color),
      ),
    );
  }

  /// Opens a course sheet, which ends on a quiz about it.
  Future<void> lesson(Lesson lesson, Subject subject) =>
      Navigator.of(_context).push(
        MaterialPageRoute<void>(
          builder: (_) => LessonScreen(
            lesson: lesson,
            color: Color(subject.color),
            onPractice: () =>
                session(subjectId: subject.id, notion: lesson.notion),
          ),
        ),
      );

  /// Goes on with the session left unfinished.
  Future<void> resume(PausedSession paused) async {
    final pack = await _ref.read(contentPackProvider.future);
    final byId = {for (final e in pack.exercises) e.id: e};
    final generators = _ref.read(generatorsProvider);
    final session = paused.restore((id) {
      final e = byId[id];
      return e == null ? null : generators.refresh(e, _random);
    });
    if (session == null) {
      return _ref.read(pausedSessionProvider.notifier).settle();
    }
    await _open(session);
  }

  Future<void> _play(List<Exercise> exercises) async {
    if (exercises.isEmpty) return;
    await _ref.read(pausedSessionProvider.notifier).settle();
    await _open(Session(exercises));
  }

  Future<void> _open(Session session) async {
    if (!_context.mounted) return;
    await Navigator.of(_context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            session.isOver ? ResultScreen(session) : SessionScreen(session),
      ),
    );
  }
}
