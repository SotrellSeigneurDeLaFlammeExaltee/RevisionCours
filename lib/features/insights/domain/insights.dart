import 'dart:math';

import 'package:fsrs/fsrs.dart';

import '../../content/domain/exercise.dart';
import '../../content/domain/lesson.dart';

/// How one notion went during a session.
class NotionResult {
  const NotionResult(this.notion, {required this.right, required this.total});

  final String notion;
  final int right;
  final int total;

  bool get mastered => right == total;
}

/// End-of-quiz summary: what went well, what to review.
class SessionReport {
  SessionReport._(this.notions);

  /// Groups first attempts by notion, weakest notions first.
  factory SessionReport.of(
    List<Exercise> played,
    Map<String, bool> firstAttempts,
  ) {
    final right = <String, int>{};
    final total = <String, int>{};
    for (final e in played) {
      final ok = firstAttempts[e.id];
      if (ok == null) continue;
      total[e.notion] = (total[e.notion] ?? 0) + 1;
      right[e.notion] = (right[e.notion] ?? 0) + (ok ? 1 : 0);
    }
    final notions = [
      for (final n in total.keys)
        NotionResult(n, right: right[n]!, total: total[n]!),
    ]..sort((a, b) => (a.right / a.total).compareTo(b.right / b.total));
    return SessionReport._(notions);
  }

  final List<NotionResult> notions;

  List<NotionResult> get toReview => [
    for (final n in notions)
      if (!n.mastered) n,
  ];

  List<NotionResult> get mastered => [
    for (final n in notions)
      if (n.mastered) n,
  ];
}

/// Exercises missed and not yet fixed, most recent first.
class MistakeBook {
  const MistakeBook([this.entries = const {}]);

  /// Exercise id → when it was last missed.
  final Map<String, DateTime> entries;

  /// A miss enters the book; a right answer takes it out.
  MistakeBook update(Map<String, bool> results, DateTime now) {
    final next = {...entries};
    for (final r in results.entries) {
      r.value ? next.remove(r.key) : next[r.key] = now;
    }
    return MistakeBook(next);
  }

  int get length => entries.length;

  /// The exercises of [pool] in the book, most recently missed first.
  List<Exercise> exercises(List<Exercise> pool, {int? limit}) {
    final found = [
      for (final e in pool)
        if (entries.containsKey(e.id)) e,
    ]..sort((a, b) => entries[b.id]!.compareTo(entries[a.id]!));
    return limit == null ? found : found.take(limit).toList();
  }

  Map<String, String> toJson() => {
    for (final e in entries.entries) e.key: e.value.toIso8601String(),
  };

  factory MistakeBook.fromJson(Map<String, dynamic> json) => MistakeBook({
    for (final e in json.entries) e.key: DateTime.parse(e.value as String),
  });
}

enum MasteryLevel { none, started, ongoing, solid }

/// How well a course sheet is known, from spaced-repetition memory.
///
/// An exercise counts fully once its memory holds three weeks
/// ([solidDays]) and is still likely to be recalled today.
class Mastery {
  Mastery([Scheduler? scheduler]) : _scheduler = scheduler ?? Scheduler();

  static const solidDays = 21.0;

  final Scheduler _scheduler;

  /// 0..1 for one exercise.
  double ofCard(Card? card, DateTime now) {
    if (card == null) return 0;
    final stability = card.stability ?? 0;
    final recall = _scheduler.getCardRetrievability(
      card,
      currentDateTime: now.toUtc(),
    );
    return min(1, stability / solidDays) * recall;
  }

  /// 0..1 average over the exercises of [notion].
  double ofNotion(
    String notion,
    List<Exercise> pool,
    Map<String, Card> cards,
    DateTime now,
  ) => _average(pool.where((e) => e.notion == notion), cards, now);

  /// 0..1 average over the exercises of a subject.
  double ofSubject(
    String subjectId,
    List<Exercise> pool,
    Map<String, Card> cards,
    DateTime now,
  ) => _average(pool.where((e) => e.subjectId == subjectId), cards, now);

  double _average(
    Iterable<Exercise> exercises,
    Map<String, Card> cards,
    DateTime now,
  ) {
    final scores = [for (final e in exercises) ofCard(cards[e.id], now)];
    if (scores.isEmpty) return 0;
    return scores.reduce((a, b) => a + b) / scores.length;
  }

  static MasteryLevel level(double score) => switch (score) {
    0 => MasteryLevel.none,
    < 0.34 => MasteryLevel.started,
    < 0.75 => MasteryLevel.ongoing,
    _ => MasteryLevel.solid,
  };
}

/// Exam dates per subject, set by the user.
class ExamCalendar {
  const ExamCalendar([this.dates = const {}]);

  /// How many days before an exam the app focuses on its subject.
  static const focusDays = 7;

  /// Subject id → day of the exam.
  final Map<String, DateTime> dates;

  ExamCalendar set(String subjectId, DateTime? day) {
    final next = {...dates};
    day == null ? next.remove(subjectId) : next[subjectId] = _day(day);
    return ExamCalendar(next);
  }

  /// Whole days from [now] to the exam of [subjectId], null if none or past.
  int? daysUntil(String subjectId, DateTime now) {
    final date = dates[subjectId];
    if (date == null) return null;
    // Rounded: a day is 23 or 25 hours long when the clocks change.
    final days = (date.difference(_day(now)).inHours / 24).round();
    return days < 0 ? null : days;
  }

  /// The nearest exam within [focusDays], if any.
  ({String subjectId, int days})? focus(DateTime now) {
    ({String subjectId, int days})? best;
    for (final id in dates.keys) {
      final d = daysUntil(id, now);
      if (d == null || d > focusDays) continue;
      if (best == null || d < best.days) best = (subjectId: id, days: d);
    }
    return best;
  }

  static DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

  Map<String, String> toJson() => {
    for (final e in dates.entries) e.key: e.value.toIso8601String(),
  };

  factory ExamCalendar.fromJson(Map<String, dynamic> json) => ExamCalendar({
    for (final e in json.entries) e.key: DateTime.parse(e.value as String),
  });
}

/// A timed mock exam graded out of 20.
class MockExam {
  const MockExam._();

  static const questions = 20;

  /// Time allowed per question.
  static const perQuestion = Duration(seconds: 60);

  /// [questions] random exercises of the subject (all if fewer).
  static List<Exercise> pick(
    List<Exercise> pool,
    String subjectId,
    Random random,
  ) => ([
    for (final e in pool)
      if (e.subjectId == subjectId) e,
  ]..shuffle(random)).take(questions).toList();

  /// Grade out of 20, rounded to the half point.
  static double grade(int right, int total) =>
      total == 0 ? 0 : (right / total * 40).round() / 2;
}

/// Twenty minutes the day before an exam: reread the weakest sheets, then
/// answer key questions, past mistakes first.
class ExamEve {
  const ExamEve({required this.lessons, required this.exercises});

  static const sheets = 3;
  static const questions = 10;

  /// The [sheets] least mastered sheets of the subject.
  final List<Lesson> lessons;

  /// Up to [questions]: missed ones, then the weak sheets', then any.
  final List<Exercise> exercises;

  factory ExamEve.plan({
    required String subjectId,
    required List<Exercise> pool,
    required List<Lesson> lessons,
    required Map<String, Card> cards,
    required MistakeBook mistakes,
    required DateTime now,
    required Random random,
    Mastery? mastery,
  }) {
    final m = mastery ?? Mastery();
    final ofSubject = [
      for (final e in pool)
        if (e.subjectId == subjectId) e,
    ]..shuffle(random);
    final score = {
      for (final l in lessons)
        if (l.subjectId == subjectId)
          l: m.ofNotion(l.notion, ofSubject, cards, now),
    };
    // Ties keep the course order.
    final weak = _weakestFirst(score);
    final chosen = weak.take(sheets).toList();
    final weakNotions = {for (final l in chosen) l.notion};
    final picked = <Exercise>[];
    final seen = <String>{};
    void add(Iterable<Exercise> candidates) {
      for (final e in candidates) {
        if (picked.length == questions) return;
        if (seen.add(e.id)) picked.add(e);
      }
    }

    add(mistakes.exercises(ofSubject));
    add(ofSubject.where((e) => weakNotions.contains(e.notion)));
    add(ofSubject);
    return ExamEve(lessons: chosen, exercises: picked);
  }

  /// Keys of [score], lowest score first, ties in insertion order.
  static List<Lesson> _weakestFirst(Map<Lesson, double> score) {
    final keys = score.keys.toList();
    final index = {for (var i = 0; i < keys.length; i++) keys[i]: i};
    return keys..sort((a, b) {
      final byScore = score[a]!.compareTo(score[b]!);
      return byScore != 0 ? byScore : index[a]!.compareTo(index[b]!);
    });
  }
}
