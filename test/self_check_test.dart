import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizz/features/content/data/content_pack_parser.dart';
import 'package:revizz/features/selfcheck/domain/self_check.dart';
import 'package:revizz/features/selfcheck/presentation/self_check_view.dart';

const _exercise = SelfCheckExercise(
  id: 'x',
  subjectId: 'R3.03',
  notion: 'n',
  explanation: 'e',
  prompt: 'Rédige une US.',
  model: 'En tant que…',
  criteria: ['Un rôle', 'Un bénéfice'],
);

Json _pack(List<String> criteria) => {
  'schemaVersion': 1,
  'version': 'v',
  'subjects': [
    {'id': 'S', 'name': 'S', 'color': '#123456'},
  ],
  'exercises': [
    {
      'id': 'e1',
      'type': 'self_check',
      'subject': 'S',
      'notion': 'n',
      'explanation': 'e',
      'prompt': 'p',
      'model': 'm',
      'criteria': criteria,
    },
  ],
};

void main() {
  test('right only when every criterion is ticked', () {
    expect(_exercise.isCorrect({0, 1}), isTrue);
    expect(_exercise.isCorrect({0}), isFalse);
    expect(_exercise.isCorrect({0, 5}), isFalse);
  });

  test('parser reads criteria and refuses a lone one', () {
    final parser = ContentPackParser(ExerciseRegistry.defaults());
    final pack = parser.parse(jsonEncode(_pack(['a', 'b'])));
    expect((pack.exercises.single as SelfCheckExercise).criteria, ['a', 'b']);
    expect(() => parser.parse(jsonEncode(_pack(['a']))), throwsFormatException);
  });

  Future<bool?> play(WidgetTester tester, {required bool tickAll}) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SelfCheckView(_exercise, onAnswered: (r) => result = r),
        ),
      ),
    );
    final reveal = find.text('Voir le corrigé');
    await tester.tap(reveal);
    await tester.pump();
    expect(find.text('Un corrigé possible'), findsNothing);
    await tester.enterText(find.byType(TextField), 'En tant qu’étudiant…');
    await tester.pump();
    await tester.tap(reveal);
    await tester.pump();
    expect(find.text('Un corrigé possible'), findsOneWidget);
    final boxes = find.byType(CheckboxListTile);
    await tester.ensureVisible(boxes.first);
    await tester.tap(boxes.first);
    if (tickAll) {
      await tester.ensureVisible(boxes.last);
      await tester.tap(boxes.last);
    }
    await tester.pump();
    await tester.ensureVisible(find.text('Valider'));
    await tester.tap(find.text('Valider'));
    await tester.pump();
    return result;
  }

  testWidgets('writing first, then honest self-grading', (tester) async {
    expect(await play(tester, tickAll: true), isTrue);
  });

  testWidgets('a missing criterion counts as wrong', (tester) async {
    expect(await play(tester, tickAll: false), isFalse);
  });
}
