import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizz/features/content/domain/exercise.dart';
import 'package:revizz/features/session/presentation/exercise_views.dart';

const exercise = McqExercise(
  id: 'm',
  subjectId: 'A',
  notion: 'n',
  explanation: 'e',
  question: 'Quel type pour un prix ?',
  choices: ['FLOAT', 'DECIMAL(10,2)', 'INT', 'VARCHAR'],
  answerIndex: 1,
);

Future<bool?> pick(WidgetTester tester, String label) async {
  bool? result;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: McqView(exercise, onAnswered: (ok) => result = ok)),
    ),
  );
  await tester.tap(find.text(label));
  await tester.pump();
  return result;
}

void main() {
  testWidgets('the right choice is accepted wherever it is shown', (
    tester,
  ) async {
    expect(await pick(tester, 'DECIMAL(10,2)'), isTrue);
  });

  testWidgets('a wrong choice is refused', (tester) async {
    expect(await pick(tester, 'FLOAT'), isFalse);
  });

  testWidgets('every choice is shown once', (tester) async {
    await pick(tester, 'INT');
    for (final choice in exercise.choices) {
      expect(find.text(choice), findsOneWidget);
    }
  });
}
