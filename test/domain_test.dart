import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart';
import 'package:revizz/features/content/data/content_pack_parser.dart';
import 'package:revizz/features/content/domain/exercise.dart';
import 'package:revizz/features/progress/domain/progress.dart';
import 'package:revizz/features/review/domain/memory.dart';
import 'package:revizz/features/session/domain/session.dart';

TrueFalseExercise tf(String id, {String subject = 'A'}) => TrueFalseExercise(
  id: id,
  subjectId: subject,
  notion: 'n',
  explanation: 'e',
  statement: 's',
  answer: true,
);

void main() {
  final parser = ContentPackParser(ExerciseRegistry.defaults());

  group('ContentPackParser', () {
    test('the bundled pack is valid', () {
      final pack = parser.parse(File('content/pack.json').readAsStringSync());
      expect(pack.exercises, isNotEmpty);
    });

    String packWith(String exercise) =>
        '{"schemaVersion":1,"version":"v","subjects":[{"id":"A","name":"A",'
        '"color":"#112233"}],"exercises":[$exercise]}';

    test('parses a multiple choice question', () {
      final pack = parser.parse(
        packWith(
          '{"id":"1","type":"mcq","subject":"A","notion":"n",'
          '"explanation":"e","question":"q","choices":["a","b"],"answer":1}',
        ),
      );
      final mcq = pack.exercises.single as McqExercise;
      expect(mcq.isCorrect(1), isTrue);
      expect(pack.subjects.single.color, 0xFF112233);
    });

    test('reads an optional diagram id', () {
      final pack = parser.parse(
        packWith(
          '{"id":"1","type":"true_false","subject":"A","notion":"n",'
          '"explanation":"e","statement":"s","answer":true,"diagram":"s_curve"}',
        ),
      );
      expect(pack.exercises.single.diagram, 's_curve');
    });

    test('reads code, order exercises and lessons', () {
      final pack = parser.parse(
        '{"schemaVersion":1,"version":"v","subjects":[{"id":"A","name":"A",'
        '"color":"#112233"}],"exercises":[{"id":"1","type":"order",'
        '"subject":"A","notion":"n","explanation":"e","code":"x = 1",'
        '"prompt":"p","lines":["a","b","c"]}],"lessons":[{"id":"l","subject":'
        '"A","title":"t","notion":"n","sections":[{"heading":"h","text":"x"}]}]}',
      );
      final order = pack.exercises.single as OrderExercise;
      expect(order.code, 'x = 1');
      expect(order.isCorrect(['a', 'b', 'c']), isTrue);
      expect(order.isCorrect(['b', 'a', 'c']), isFalse);
      expect(pack.lessonsOf('A').single.sections.single.heading, 'h');
    });

    for (final (reason, exercise) in [
      (
        'unknown type',
        '{"id":"1","type":"x","subject":"A","notion":"n","explanation":"e"}',
      ),
      (
        'unknown subject',
        '{"id":"1","type":"true_false","subject":"Z","notion":"n","explanation":"e","statement":"s","answer":true}',
      ),
      (
        'answer out of range',
        '{"id":"1","type":"mcq","subject":"A","notion":"n","explanation":"e","question":"q","choices":["a","b"],"answer":2}',
      ),
      (
        'missing field',
        '{"id":"1","type":"true_false","subject":"A","notion":"n","explanation":"e","answer":true}',
      ),
      (
        'too few lines to order',
        '{"id":"1","type":"order","subject":"A","notion":"n","explanation":"e","prompt":"p","lines":["a","b"]}',
      ),
      (
        'malformed diagram id',
        '{"id":"1","type":"true_false","subject":"A","notion":"n","explanation":"e","statement":"s","answer":true,"diagram":"../x"}',
      ),
    ]) {
      test('rejects $reason', () {
        expect(() => parser.parse(packWith(exercise)), throwsFormatException);
      });
    }
  });

  group('ProgressRules', () {
    const rules = ProgressRules();
    final monday = DateTime(2026, 12, 7, 20);

    test('first session starts a streak of 1', () {
      final p = rules.completeSession(const Progress(), monday, 50);
      expect((p.streak, p.xp), (1, 50));
      expect(rules.status(p, monday), StreakStatus.safe);
    });

    test('consecutive days grow the streak, same day does not', () {
      var p = rules.completeSession(const Progress(), monday, 0);
      p = rules.completeSession(p, monday.add(const Duration(hours: 2)), 0);
      expect(p.streak, 1);
      p = rules.completeSession(p, monday.add(const Duration(days: 1)), 0);
      expect(p.streak, 2);
    });

    test('a missed day uses a freeze, otherwise the streak restarts', () {
      final start = Progress(streak: 5, freezes: 1, lastSessionDay: monday);
      final wednesday = monday.add(const Duration(days: 2));
      expect(rules.status(start, wednesday), StreakStatus.atRisk);
      final kept = rules.completeSession(start, wednesday, 0);
      expect((kept.streak, kept.freezes), (6, 0));

      final noFreeze = Progress(streak: 5, lastSessionDay: monday);
      expect(rules.visibleStreak(noFreeze, wednesday), 0);
      expect(rules.completeSession(noFreeze, wednesday, 0).streak, 1);
    });

    test('a freeze is earned every 7 days', () {
      final p = Progress(streak: 6, lastSessionDay: monday);
      final next = rules.completeSession(
        p,
        monday.add(const Duration(days: 1)),
        0,
      );
      expect(next.freezes, 1);
    });

    test('daylight saving change does not break the streak', () {
      final p = Progress(streak: 3, lastSessionDay: DateTime(2026, 10, 24));
      expect(rules.completeSession(p, DateTime(2026, 10, 25, 9), 0).streak, 4);
    });

    test('levels start with endowed progress', () {
      expect(Progress.initial.level, 1);
      expect(Progress.initial.levelProgress, closeTo(0.2, 1e-9));
      expect(const Progress(xp: 100).level, 2);
    });
  });

  group('XpRules', () {
    test('combo bonus is capped', () {
      const xp = XpRules();
      expect(xp.forAnswer(correct: true, combo: 1), 10);
      expect(xp.forAnswer(correct: true, combo: 4), 14);
      expect(xp.forAnswer(correct: true, combo: 50), 20);
      expect(xp.forAnswer(correct: false, combo: 0), 0);
    });
  });

  group('SessionPlanner', () {
    final now = DateTime.utc(2026, 12, 10);
    Card dueIn(int days) => Card(cardId: 0, due: now.add(Duration(days: days)));

    test('due cards first, then new ones, then later ones', () {
      final planned = SessionPlanner(Random(1)).plan(
        pool: [tf('later'), tf('new'), tf('due')],
        cards: {'later': dueIn(5), 'due': dueIn(-1)},
        now: now,
        size: 2,
      );
      expect(planned.map((e) => e.id), unorderedEquals(['due', 'new']));
    });

    test('filters by subject', () {
      final planned = SessionPlanner().plan(
        pool: [
          tf('a'),
          tf('b', subject: 'B'),
        ],
        cards: {},
        now: now,
        subjectId: 'B',
      );
      expect(planned.single.id, 'b');
    });
  });

  test('SessionPlanner can focus on one lesson notion', () {
    final pool = [
      tf('1'),
      TrueFalseExercise(
        id: '2',
        subjectId: 'A',
        notion: 'sessions',
        explanation: 'e',
        statement: 's',
        answer: true,
      ),
    ];
    final plan = SessionPlanner().plan(
      pool: pool,
      cards: {},
      now: DateTime.utc(2026),
      notion: 'sessions',
    );
    expect(plan.map((e) => e.id), ['2']);
  });

  test('Memory schedules a right answer later than a wrong one', () {
    final now = DateTime.utc(2026, 12, 10);
    final memory = Memory();
    final right = memory.review(null, correct: true, now: now);
    final wrong = memory.review(null, correct: false, now: now);
    expect(right.due.isAfter(wrong.due), isTrue);
  });

  test('Session re-asks a wrong answer once and keeps the first result', () {
    final session = Session([tf('a'), tf('b')]);
    session.answer(correct: false);
    session.next();
    session.answer(correct: true);
    session.next();
    expect(session.current.id, 'a');
    session.answer(correct: false);
    session.next();
    expect(session.isOver, isTrue);
    expect(session.firstAttempts, {'a': false, 'b': true});
    expect(session.correctCount, 1);
  });
}
