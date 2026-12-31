import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizz/features/content/data/content_pack_parser.dart';
import 'package:revizz/features/content/domain/code_highlighter.dart';
import 'package:revizz/features/content/presentation/content_widgets.dart';

void main() {
  const highlighter = CodeHighlighter();
  Map<String, TokenKind> kinds(String code) => {
    for (final t in highlighter.tokenize(code))
      if (t.kind != TokenKind.plain) t.text: t.kind,
  };

  test('PHP', () {
    expect(kinds(r"echo htmlspecialchars($nom ?? 'x'); // d'abord"), {
      'echo': TokenKind.keyword,
      'htmlspecialchars': TokenKind.call,
      r'$nom': TokenKind.variable,
      "'x'": TokenKind.string,
      "// d'abord": TokenKind.comment,
    });
  });

  test('SQL', () {
    expect(kinds('SELECT MAX(prix) FROM t WHERE id = 12 -- le plus cher'), {
      'SELECT': TokenKind.keyword,
      'MAX': TokenKind.call,
      'FROM': TokenKind.keyword,
      'WHERE': TokenKind.keyword,
      '12': TokenKind.number,
      '-- le plus cher': TokenKind.comment,
    });
  });

  test('traps: French apostrophes, URLs, decrements', () {
    expect(kinds("l'id d'un client"), isEmpty);
    expect(kinds('http://localhost/x'), isEmpty);
    expect(kinds(r'$i--; $j'), {
      r'$i': TokenKind.variable,
      r'$j': TokenKind.variable,
    });
    expect(kinds("'sans fin"), isEmpty);
  });

  test('no snippet of the pack is altered', () {
    final pack = ContentPackParser(ExerciseRegistry.defaults())
        .parse(File('content/pack.json').readAsStringSync());
    final snippets = [
      for (final l in pack.lessons)
        for (final s in l.sections) ?s.code,
      for (final e in pack.exercises) ?e.code,
    ];
    expect(snippets.length, greaterThan(100));
    for (final code in snippets) {
      expect(highlighter.tokenize(code).map((t) => t.text).join(), code);
    }
  });

  test('every color is readable on the code background', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + 0.05;
      final y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    for (final brightness in Brightness.values) {
      final background = ColorScheme.fromSeed(
        seedColor: const Color(0xFFFF7A1A),
        brightness: brightness,
      ).surfaceContainerHighest;
      for (final kind in TokenKind.values) {
        final color = CodeColors.of(kind, brightness);
        if (color == null) continue;
        expect(
          contrast(color, background),
          greaterThanOrEqualTo(4.5),
          reason: '$kind $brightness',
        );
      }
    }
  });
}
