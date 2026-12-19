import '../../content/domain/exercise.dart';

/// Write a SQL query; it is right when it returns the same rows as the
/// reference query, whatever its wording or its column aliases.
class SqlQueryExercise extends Exercise {
  const SqlQueryExercise({
    required super.id,
    required super.subjectId,
    required super.notion,
    required super.explanation,
    super.diagram,
    super.code,
    required this.question,
    required this.setup,
    required this.expected,
    this.ordered = false,
  });

  final String question;

  /// SQL creating and filling the practice database (from the pack).
  final String setup;

  /// The reference query, shown as the correction.
  final String expected;

  /// True when the order of the rows matters (the question asks for a sort).
  final bool ordered;

  @override
  String get text => question;
}

/// Rows returned by a query; values are numbers, texts or null.
class SqlResult {
  const SqlResult(this.columns, this.rows);

  final List<String> columns;
  final List<List<Object?>> rows;
}

/// A query the engine refused or could not run, with a message to show.
class SqlError implements Exception {
  const SqlError(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Runs a query on a fresh copy of a practice database.
abstract interface class SqlEngine {
  /// Throws [SqlError] when the query is refused or fails.
  SqlResult run(String setup, String query);

  /// The tables of the database and their columns, to help write queries.
  Map<String, List<String>> tables(String setup);
}

/// What a practice query may contain: one read-only statement.
abstract final class SqlGuard {
  static const maxLength = 2000;
  static final _forbidden = RegExp(
    r'\b(attach|detach|pragma|insert|update|delete|drop|create|alter|replace|'
    r'vacuum|reindex|recursive|load_extension)\b',
    caseSensitive: false,
  );

  /// Null when the query may run, else why it may not.
  static String? check(String query) {
    final q = query.trim().replaceFirst(RegExp(r';\s*$'), '');
    if (q.isEmpty) return 'Écris une requête.';
    if (q.length > maxLength) return 'Requête trop longue.';
    if (!RegExp(r'^(select|with)\b', caseSensitive: false).hasMatch(q)) {
      return 'Ici, seules les requêtes SELECT sont permises.';
    }
    if (q.contains(';')) return 'Une seule requête à la fois.';
    final word = _forbidden.firstMatch(_withoutStrings(q));
    if (word != null) return '« ${word[0]} » n\'est pas permis ici.';
    return null;
  }

  /// The query without its string literals, so 'delete' in a text is fine.
  static String _withoutStrings(String q) =>
      q.replaceAll(RegExp("'[^']*'"), "''");
}

/// Compares the rows of two results.
abstract final class SqlJudge {
  static bool same(
    SqlResult expected,
    SqlResult actual, {
    required bool ordered,
  }) {
    if (expected.columns.length != actual.columns.length) return false;
    if (expected.rows.length != actual.rows.length) return false;
    final a = [for (final r in expected.rows) _key(r)];
    final b = [for (final r in actual.rows) _key(r)];
    if (!ordered) {
      a.sort();
      b.sort();
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// A row as text; numbers are rounded so 2 and 2.0 are equal.
  static String _key(List<Object?> row) => [
    for (final v in row)
      switch (v) {
        null => '∅',
        num n => (n * 1e6).round().toString(),
        _ => 's:$v',
      },
  ].join('\u0001');
}
