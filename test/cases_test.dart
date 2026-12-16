import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:revizz/features/content/data/content_pack_parser.dart';

Map<String, dynamic> _tf(String id, {String subject = 'A'}) => {
  'id': id,
  'type': 'true_false',
  'subject': subject,
  'notion': '$subject · Notion',
  'explanation': 'Parce que.',
  'statement': 'Vrai ?',
  'answer': true,
};

String _pack({
  List<Map<String, dynamic>> extra = const [],
  required List<Map<String, dynamic>> steps,
  String subject = 'A',
}) => jsonEncode({
  'schemaVersion': 1,
  'version': '2026-12-16',
  'subjects': [
    {'id': 'A', 'name': 'Matière A', 'color': '#FF0000'},
    {'id': 'B', 'name': 'Matière B', 'color': '#00FF00', 'icon': '🎲'},
  ],
  'exercises': [
    _tf('a1'),
    _tf('a2'),
    _tf('a3'),
    _tf('b1', subject: 'B'),
    ...extra,
  ],
  'cases': [
    {
      'id': 'cas-a',
      'subject': subject,
      'title': 'Un projet',
      'context': 'La situation.',
      'steps': steps,
    },
  ],
});

List<Map<String, dynamic>> _steps(List<String> ids) => [
  for (final id in ids) {'brief': 'Étape $id', 'exercise': id},
];

void main() {
  final parser = ContentPackParser(ExerciseRegistry.defaults());

  test('a case links its steps to exercises of the pack', () {
    final pack = parser.parse(_pack(steps: _steps(['a1', 'a2', 'a3'])));
    final study = pack.casesOf('A').single;
    expect(study.steps.map((s) => s.exercise.id), ['a1', 'a2', 'a3']);
    expect(study.steps.first.brief, 'Étape a1');
    expect(pack.casesOf('B'), isEmpty);
    expect(pack.subject('A')!.icon, '📘', reason: 'icône par défaut');
    expect(pack.subject('B')!.icon, '🎲');
  });

  test('a case is refused if a step is unknown or of another subject', () {
    expect(
      () => parser.parse(_pack(steps: _steps(['a1', 'a2', 'zz']))),
      throwsFormatException,
    );
    expect(
      () => parser.parse(_pack(steps: _steps(['a1', 'a2', 'b1']))),
      throwsFormatException,
    );
    expect(
      () => parser.parse(_pack(steps: _steps(['a1', 'a2']))),
      throwsFormatException,
      reason: 'au moins 3 étapes',
    );
  });

  test('steps of a kind this version cannot play are left out', () {
    final future = {..._tf('a4'), 'type': 'drawing'};
    final pack = parser.parse(
      _pack(extra: [future], steps: _steps(['a1', 'a4', 'a2', 'a3'])),
    );
    expect(pack.cases.single.steps, hasLength(3));
  });

  test('every bundled case is playable and trains notions with a sheet', () {
    final pack = parser.parse(File('content/pack.json').readAsStringSync());
    final notions = {for (final l in pack.lessons) l.notion};
    expect(pack.cases, isNotEmpty);
    for (final study in pack.cases) {
      expect(study.steps.length, inInclusiveRange(3, 12));
      for (final step in study.steps) {
        expect(notions, contains(step.exercise.notion), reason: study.id);
      }
    }
  });
}
