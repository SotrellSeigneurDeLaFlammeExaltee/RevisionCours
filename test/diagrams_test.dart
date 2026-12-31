import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizz/features/content/data/content_pack_parser.dart';
import 'package:revizz/features/diagrams/presentation/diagrams.dart';

void main() {
  final pack = ContentPackParser(ExerciseRegistry.defaults())
      .parse(File('content/pack.json').readAsStringSync());
  final ids = {
    for (final e in pack.exercises) ?e.diagram,
    for (final l in pack.lessons)
      for (final s in l.sections) ?s.diagram,
  };

  test('every diagram used by the bundled pack is drawn by the app', () {
    expect(ids, isNotEmpty);
    for (final id in ids) {
      expect(DiagramRegistry.defaults.knows(id), isTrue, reason: id);
    }
  });

  for (final id in ids) {
    testWidgets('diagram $id fits a small phone', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Builder(
                builder: (c) => DiagramRegistry.defaults.build(c, id),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(DiagramCard), findsOneWidget);
    });
  }

  testWidgets('an unknown diagram draws nothing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) => DiagramRegistry.defaults.build(c, 'from_the_future'),
        ),
      ),
    );
    expect(find.byType(DiagramCard), findsNothing);
  });
}
