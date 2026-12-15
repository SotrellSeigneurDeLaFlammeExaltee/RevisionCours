import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizz/features/content/domain/exercise.dart';
import 'package:revizz/features/session/presentation/order_view.dart';

const exercise = OrderExercise(
  id: 'o',
  subjectId: 'A',
  notion: 'n',
  explanation: 'e',
  prompt: 'Remets les lignes',
  lines: ['session_start();', r'$_SESSION = [];', 'session_destroy();'],
);

Future<bool?> play(WidgetTester tester, List<String> taps) async {
  bool? result;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: OrderView(exercise, onAnswered: (ok) => result = ok),
      ),
    ),
  );
  for (final line in taps) {
    await tester.tap(find.text(line).last);
    await tester.pump();
  }
  await tester.tap(find.text('Valider'));
  await tester.pump();
  return result;
}

void main() {
  testWidgets('the right order is accepted', (tester) async {
    expect(await play(tester, exercise.lines), isTrue);
  });

  testWidgets('a wrong order is refused and the solution shown', (
    tester,
  ) async {
    final wrong = exercise.lines.reversed.toList();
    expect(await play(tester, wrong), isFalse);
    expect(find.text('Le bon ordre :'), findsOneWidget);
  });
}
