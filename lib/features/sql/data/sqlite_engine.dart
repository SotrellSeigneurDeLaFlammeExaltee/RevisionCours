import 'package:sqlite3/sqlite3.dart' hide SqlError;

import '../domain/sql.dart';

/// [SqlEngine] on an in-memory SQLite database, rebuilt for every query and
/// set read-only before the user's query runs.
class SqliteEngine implements SqlEngine {
  const SqliteEngine();

  /// Rows kept, so a cross join cannot flood the screen.
  static const maxRows = 200;

  @override
  SqlResult run(String setup, String query) {
    final refused = SqlGuard.check(query);
    if (refused != null) throw SqlError(refused);
    final db = sqlite3.openInMemory();
    try {
      db.execute(setup);
      db.execute('PRAGMA query_only = ON');
      final stmt = db.prepare(query.trim().replaceFirst(RegExp(r';\s*$'), ''));
      try {
        final cursor = stmt.selectCursor();
        final rows = <List<Object?>>[];
        while (rows.length < maxRows && cursor.moveNext()) {
          rows.add([for (final v in cursor.current.values) _plain(v)]);
        }
        return SqlResult(List.of(cursor.columnNames), rows);
      } finally {
        stmt.close();
      }
    } on SqliteException catch (e) {
      throw SqlError(_french(e.message));
    } finally {
      db.close();
    }
  }

  @override
  Map<String, List<String>> tables(String setup) {
    final db = sqlite3.openInMemory();
    try {
      db.execute(setup);
      final names = db.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' ORDER BY rowid",
      );
      return {
        for (final row in names)
          row['name'] as String: [
            for (final c in db.select('SELECT name FROM pragma_table_info(?)', [
              row['name'],
            ]))
              c['name'] as String,
          ],
      };
    } finally {
      db.close();
    }
  }

  static Object? _plain(Object? v) =>
      v is num || v is String ? v : v?.toString();

  static String _french(String message) {
    final m = message.toLowerCase();
    if (m.startsWith('no such table')) {
      return 'Table inconnue : ${message.split(':').last.trim()}';
    }
    if (m.startsWith('no such column')) {
      return 'Colonne inconnue : ${message.split(':').last.trim()}';
    }
    if (m.contains('syntax error')) return 'Erreur de syntaxe : $message';
    if (m.contains('ambiguous column')) {
      return 'Colonne ambiguë (précise la table) : '
          '${message.split(':').last.trim()}';
    }
    return message;
  }
}
