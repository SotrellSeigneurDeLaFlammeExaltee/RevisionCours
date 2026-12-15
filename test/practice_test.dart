import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizz/features/content/data/content_pack_parser.dart';
import 'package:revizz/features/content/domain/exercise.dart';
import 'package:revizz/features/session/presentation/practice_views.dart';

final parser = ContentPackParser(ExerciseRegistry.defaults());

Exercise parseOne(String fields) => parser
    .parse(
      '{"schemaVersion":1,"version":"v","subjects":[{"id":"A","name":"A",'
      '"color":"#112233"}],"exercises":[{"id":"1","subject":"A",'
      '"notion":"n","explanation":"e",$fields}]}',
    )
    .exercises
    .single;

Future<bool?> host(
  WidgetTester tester,
  Widget Function(ValueChanged<bool>) build,
) async {
  bool? result;
  await tester.pumpWidget(
    MaterialApp(home: Scaffold(body: build((ok) => result = ok))),
  );
  return result;
}

void main() {
  group('parsing', () {
    test('a fill-in-the-blank needs one answer per blank', () {
      final e = parseOne(
        '"type":"fill_blank","prompt":"p",'
        '"template":"SELECT ___ FROM ___","answers":["*","t"],'
        '"distractors":["x"]',
      ) as FillBlankExercise;
      expect(e.isCorrect(['*', 't']), isTrue);
      expect(e.fill(['*']), 'SELECT * FROM ___');
      expect(
        () => parseOne(
          '"type":"fill_blank","prompt":"p","template":"a ___",'
          '"answers":["x","y"]',
        ),
        throwsFormatException,
      );
    });

    test('a find-the-bug points inside the code', () {
      final e = parseOne(
        '"type":"find_bug","prompt":"p","lines":["a","b","c"],"bug":2',
      ) as FindBugExercise;
      expect(e.isCorrect(2), isTrue);
      expect(
        () => parseOne(
          '"type":"find_bug","prompt":"p","lines":["a","b","c"],"bug":3',
        ),
        throwsFormatException,
      );
    });

    test('a match has 3 to 6 pairs', () {
      final e = parseOne(
        '"type":"match","prompt":"p",'
        '"pairs":[["a","1"],["b","2"],["c","3"]]',
      ) as MatchExercise;
      expect(e.matches(0, 0), isTrue);
      expect(e.matches(0, 1), isFalse);
      expect(
        () => parseOne('"type":"match","prompt":"p","pairs":[["a","1"]]'),
        throwsFormatException,
      );
    });
  });

  group('short answers', () {
    const e = ShortAnswerExercise(
      id: '1',
      subjectId: 'A',
      notion: 'n',
      explanation: 'e',
      question: 'q',
      answers: ['3 1 2', 'trois un deux'],
    );

    test('ignore case, spaces and list separators', () {
      expect(e.isCorrect('  3, 1, 2 '), isTrue);
      expect(e.isCorrect('3;1;2'), isTrue);
      expect(e.isCorrect('3,1,2'), isFalse);
      expect(e.isCorrect('3; 1; 2'), isTrue);
      expect(e.isCorrect('Trois  UN deux'), isTrue);
      expect(e.isCorrect(''), isFalse);
    });

    test('accept close numbers with a tolerance', () {
      const n = ShortAnswerExercise(
        id: '1',
        subjectId: 'A',
        notion: 'n',
        explanation: 'e',
        question: 'q',
        answers: ['0.25'],
        tolerance: 0.01,
      );
      expect(n.isCorrect('0,25'), isTrue);
      expect(n.isCorrect('0.255'), isTrue);
      expect(n.isCorrect('0.3'), isFalse);
    });
  });

  group('views', () {
    testWidgets('fill the blanks from the bank', (tester) async {
      bool? result;
      const e = FillBlankExercise(
        id: '1',
        subjectId: 'A',
        notion: 'n',
        explanation: 'e',
        prompt: 'p',
        template: 'SELECT ___ FROM ___',
        answers: ['nom', 'Client'],
        distractors: ['WHERE'],
      );
      await host(
        tester,
        (done) => FillBlankView(e, onAnswered: (ok) => done(result = ok)),
      );
      await tester.tap(find.text('nom'));
      await tester.pump();
      await tester.tap(find.text('Client'));
      await tester.pump();
      await tester.tap(find.text('Valider'));
      await tester.pump();
      expect(result, isTrue);
    });

    testWidgets('tap the faulty line', (tester) async {
      bool? result;
      const e = FindBugExercise(
        id: '1',
        subjectId: 'A',
        notion: 'n',
        explanation: 'e',
        prompt: 'p',
        lines: ['int a = 1;', 'int b = a +;', 'print(b);'],
        bugIndex: 1,
      );
      await host(
        tester,
        (done) => FindBugView(e, onAnswered: (ok) => done(result = ok)),
      );
      await tester.tap(find.text('print(b);'));
      await tester.pump();
      expect(result, isFalse);
    });

    testWidgets('type an answer', (tester) async {
      bool? result;
      const e = ShortAnswerExercise(
        id: '1',
        subjectId: 'A',
        notion: 'n',
        explanation: 'e',
        question: 'q',
        answers: ['42'],
      );
      await host(
        tester,
        (done) => ShortAnswerView(e, onAnswered: (ok) => done(result = ok)),
      );
      await tester.enterText(find.byType(TextField), '42');
      await tester.pump();
      await tester.tap(find.text('Valider'));
      await tester.pump();
      expect(result, isTrue);
    });

    testWidgets('match every pair without a mistake', (tester) async {
      bool? result;
      const e = MatchExercise(
        id: '1',
        subjectId: 'A',
        notion: 'n',
        explanation: 'e',
        prompt: 'p',
        pairs: [('GET', 'lire'), ('POST', 'envoyer'), ('DELETE', 'supprimer')],
      );
      await host(
        tester,
        (done) => MatchView(e, onAnswered: (ok) => done(result = ok)),
      );
      for (final (left, right) in e.pairs) {
        await tester.tap(find.text(left));
        await tester.pump();
        await tester.tap(find.text(right));
        await tester.pump();
      }
      expect(result, isTrue);
    });
  });
}
