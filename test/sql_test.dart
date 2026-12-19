import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizz/core/providers.dart';
import 'package:revizz/features/content/data/content_pack_parser.dart';
import 'package:revizz/features/sql/data/sqlite_engine.dart';
import 'package:revizz/features/sql/domain/sql.dart';
import 'package:revizz/features/sql/presentation/sql_query_view.dart';

const setup = '''
CREATE TABLE t (id INTEGER, nom TEXT, prix REAL);
INSERT INTO t VALUES (1, 'a', 2), (2, 'b', 3.5), (3, 'c', 2);
''';

void main() {
  const engine = SqliteEngine();

  group('SqlGuard', () {
    test('accepts one SELECT, with or without a final ;', () {
      expect(SqlGuard.check('SELECT * FROM t'), isNull);
      expect(SqlGuard.check('select nom from t;  '), isNull);
      expect(SqlGuard.check("SELECT * FROM t WHERE nom = 'delete'"), isNull);
    });

    test('refuses writes, several statements and pragmas', () {
      expect(SqlGuard.check('DELETE FROM t'), isNotNull);
      expect(SqlGuard.check('SELECT 1; DROP TABLE t'), isNotNull);
      expect(SqlGuard.check("ATTACH 'x.db' AS x"), isNotNull);
      expect(SqlGuard.check('SELECT * FROM pragma_table_info(1)'), isNull);
      expect(
        SqlGuard.check('WITH RECURSIVE r AS (SELECT 1) SELECT 1'),
        isNotNull,
      );
      expect(SqlGuard.check(''), isNotNull);
    });
  });

  group('SqliteEngine', () {
    test('runs a query on a fresh database', () {
      final r = engine.run(setup, 'SELECT nom FROM t WHERE prix = 2');
      expect(r.columns, ['nom']);
      expect(r.rows, [
        ['a'],
        ['c'],
      ]);
    });

    test('explains errors in French', () {
      expect(
        () => engine.run(setup, 'SELECT * FROM u'),
        throwsA(
          isA<SqlError>().having(
            (e) => e.message,
            'message',
            contains('Table inconnue'),
          ),
        ),
      );
      expect(
        () => engine.run(setup, 'DELETE FROM t'),
        throwsA(isA<SqlError>()),
      );
    });

    test('lists tables and columns', () {
      expect(engine.tables(setup), {
        't': ['id', 'nom', 'prix'],
      });
    });
  });

  group('SqlJudge', () {
    SqlResult run(String q) => engine.run(setup, q);

    test('ignores aliases and, unless asked, the order', () {
      final expected = run('SELECT nom, prix FROM t ORDER BY nom');
      expect(
        SqlJudge.same(
          expected,
          run('SELECT nom AS n, prix p FROM t ORDER BY nom DESC'),
          ordered: false,
        ),
        isTrue,
      );
      expect(
        SqlJudge.same(
          expected,
          run('SELECT nom, prix FROM t ORDER BY nom DESC'),
          ordered: true,
        ),
        isFalse,
      );
    });

    test('2 and 2.0 are equal, different rows are not', () {
      expect(
        SqlJudge.same(run('SELECT 2'), run('SELECT 2.0'), ordered: false),
        isTrue,
      );
      expect(
        SqlJudge.same(
          run('SELECT nom FROM t'),
          run("SELECT nom FROM t WHERE nom <> 'a'"),
          ordered: false,
        ),
        isFalse,
      );
      expect(
        SqlJudge.same(
          run('SELECT nom FROM t'),
          run('SELECT nom, prix FROM t'),
          ordered: false,
        ),
        isFalse,
      );
    });
  });

  test('every SQL exercise of the pack runs and finds rows', () {
    final pack = ContentPackParser(ExerciseRegistry.defaults())
        .parse(File('content/pack.json').readAsStringSync());
    final sql = pack.exercises.whereType<SqlQueryExercise>().toList();
    expect(sql, hasLength(greaterThanOrEqualTo(20)));
    for (final e in sql) {
      expect(engine.run(e.setup, e.expected).rows, isNotEmpty, reason: e.id);
    }
  });

  test('the parser refuses an unknown database or a writing query', () {
    String pack(String exercise) => '''
{"schemaVersion": 1, "version": "x",
 "subjects": [{"id": "S", "name": "S", "color": "#112233"}],
 "databases": [{"id": "db", "sql": "CREATE TABLE t (a INT); INSERT INTO t VALUES (1);"}],
 "exercises": [$exercise]}''';
    final parser = ContentPackParser(ExerciseRegistry.defaults());
    const base =
        '"id": "e", "type": "sql_query", "subject": "S", "notion": "n", '
        '"explanation": "x", "question": "q"';
    expect(
      parser
          .parse(
            pack('{$base, "database": "db", "expected": "SELECT a FROM t"}'),
          )
          .exercises
          .single,
      isA<SqlQueryExercise>(),
    );
    expect(
      () => parser.parse(
        pack('{$base, "database": "zz", "expected": "SELECT a FROM t"}'),
      ),
      throwsFormatException,
    );
    expect(
      () => parser.parse(
        pack('{$base, "database": "db", "expected": "DELETE FROM t"}'),
      ),
      throwsFormatException,
    );
  });

  testWidgets('the view tries, then grades a query', (tester) async {
    const exercise = SqlQueryExercise(
      id: 'e',
      subjectId: 'S',
      notion: 'n',
      explanation: 'x',
      question: 'Les noms à 2 €',
      setup: setup,
      expected: 'SELECT nom FROM t WHERE prix = 2',
    );
    bool? graded;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sqlEngineProvider.overrideWithValue(engine)],
        child: MaterialApp(
          home: Scaffold(
            body: SqlQueryView(exercise, onAnswered: (ok) => graded = ok),
          ),
        ),
      ),
    );
    final input = find.byKey(const ValueKey('sql-input'));
    await tester.enterText(input, 'SELECT nom FROM x');
    await tester.pump();
    await tester.tap(find.text('Tester'));
    await tester.pump();
    expect(find.textContaining('Table inconnue'), findsOneWidget);
    expect(graded, isNull);

    await tester.enterText(input, "SELECT nom FROM t WHERE nom IN ('a', 'c')");
    await tester.pump();
    await tester.ensureVisible(find.text('Valider'));
    await tester.tap(find.text('Valider'));
    await tester.pump();
    expect(graded, isTrue);
  });
}
