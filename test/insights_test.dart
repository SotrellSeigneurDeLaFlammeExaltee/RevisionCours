import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart';
import 'package:revizz/features/content/domain/exercise.dart';
import 'package:revizz/features/insights/domain/insights.dart';
import 'package:revizz/features/review/domain/memory.dart';

TrueFalseExercise tf(String id, {String notion = 'n', String subject = 'A'}) =>
    TrueFalseExercise(
      id: id,
      subjectId: subject,
      notion: notion,
      explanation: 'e',
      statement: 's',
      answer: true,
    );

void main() {
  final now = DateTime(2026, 12, 15, 10);

  test('the report puts the weakest notions first', () {
    final played = [
      tf('1', notion: 'SQL'),
      tf('2', notion: 'SQL'),
      tf('3', notion: 'PHP'),
    ];
    final r = SessionReport.of(played, {'1': true, '2': false, '3': true});
    expect(r.notions.first.notion, 'SQL');
    expect(r.toReview.single.right, 1);
    expect(r.mastered.single.notion, 'PHP');
  });

  test('a miss enters the mistake book, a right answer takes it out', () {
    var book = const MistakeBook().update({'a': false, 'b': false}, now);
    book = book.update({'a': true}, now.add(const Duration(days: 1)));
    expect(book.entries.keys, ['b']);
    final again = MistakeBook.fromJson(book.toJson());
    expect(again.exercises([tf('a'), tf('b')]).single.id, 'b');
  });

  test('mastery grows with reviews and starts at zero', () {
    final mastery = Mastery();
    expect(mastery.ofCard(null, now), 0);
    final memory = Memory();
    Card? card;
    var t = now.toUtc();
    for (var i = 0; i < 6; i++) {
      card = memory.review(card, correct: true, now: t);
      t = card.due;
    }
    final score = mastery.ofCard(card, t);
    expect(score, greaterThan(0.5));
    expect(Mastery.level(score), isNot(MasteryLevel.none));
  });

  test('the exam calendar focuses on the nearest exam within 7 days', () {
    var cal = const ExamCalendar()
        .set('R3.07', DateTime(2026, 12, 20))
        .set('R3.09', DateTime(2026, 12, 18))
        .set('R3.08', DateTime(2027, 1, 30));
    expect(cal.focus(now), (subjectId: 'R3.09', days: 3));
    expect(cal.daysUntil('R3.08', now), 46);
    cal = ExamCalendar.fromJson(cal.set('R3.09', null).toJson());
    expect(cal.focus(now)?.subjectId, 'R3.07');
    expect(cal.daysUntil('R3.07', DateTime(2026, 12, 21)), isNull);
  });

  test('the planner gives most of the session to the focused subject', () {
    final pool = [
      for (var i = 0; i < 30; i++) tf('a$i', subject: 'A'),
      for (var i = 0; i < 30; i++) tf('b$i', subject: 'B'),
    ];
    final plan = SessionPlanner(Random(1))
        .plan(pool: pool, cards: const {}, now: now, focusSubjectId: 'B');
    expect(plan, hasLength(10));
    expect(plan.where((e) => e.subjectId == 'B'), hasLength(6));
    expect(plan.map((e) => e.id).toSet(), hasLength(10));
  });

  test('a mock exam takes 20 questions of the subject and grades /20', () {
    final pool = [
      for (var i = 0; i < 30; i++) tf('a$i', subject: 'A'),
      tf('b', subject: 'B'),
    ];
    final exam = MockExam.pick(pool, 'A', Random(2));
    expect(exam, hasLength(20));
    expect(exam.every((e) => e.subjectId == 'A'), isTrue);
    expect(MockExam.grade(13, 20), 13);
    expect(MockExam.grade(7, 9), 15.5);
    expect(MockExam.grade(0, 0), 0);
  });
}
