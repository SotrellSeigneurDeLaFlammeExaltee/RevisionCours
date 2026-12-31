/// What a piece of code is, for coloring.
enum TokenKind { plain, keyword, string, comment, number, variable, call }

typedef CodeToken = ({String text, TokenKind kind});

/// Splits a snippet into tokens, whatever its language.
///
/// The courses mix PHP, Java, SQL, HTML and shell, often in one snippet, so
/// one small lexer covers what they share. It never fails: what it does not
/// recognise stays plain, and joining the tokens gives the code back.
class CodeHighlighter {
  const CodeHighlighter();

  static const _keywords = {
    // PHP and Java
    'abstract', 'as', 'boolean', 'break', 'case', 'catch', 'char', 'class', //
    'const', 'continue', 'default', 'do', 'double', 'echo', 'else', 'elseif',
    'enum', 'exit', 'extends', 'false', 'final', 'finally', 'float', 'fn',
    'for', 'foreach', 'function', 'global', 'if', 'implements', 'import',
    'instanceof', 'int', 'interface', 'long', 'match', 'mixed', 'namespace',
    'new', 'null', 'package', 'print', 'private', 'protected', 'public',
    'readonly', 'record', 'require', 'require_once', 'include',
    'include_once', 'return', 'static', 'string', 'super', 'switch',
    'synchronized', 'this', 'throw', 'throws', 'true', 'try', 'use', 'var',
    'void', 'while',
    // SQL, written in capitals in the courses
    'ADD', 'AFTER', 'ALTER', 'AND', 'AS', 'ASC', 'AUTO_INCREMENT', 'BEFORE',
    'BEGIN', 'BETWEEN', 'BY', 'CALL', 'CASE', 'CHAR', 'CHECK', 'CLOSE',
    'COMMIT', 'CONSTRAINT', 'CONTINUE', 'CREATE', 'CURSOR', 'DATABASE', 'DATE',
    'DECIMAL', 'DECLARE', 'DEFAULT', 'DELETE', 'DELIMITER', 'DESC',
    'DETERMINISTIC', 'DISTINCT', 'DO', 'DROP', 'EACH', 'ELSE', 'ELSEIF', 'END',
    'EXISTS', 'FETCH', 'FOR', 'FOREIGN', 'FOUND', 'FROM', 'FUNCTION', 'GROUP',
    'HANDLER', 'HAVING', 'IF', 'IN', 'INNER', 'INOUT', 'INSERT', 'INT', 'INTO',
    'IS', 'JOIN', 'KEY', 'LEFT', 'LIKE', 'LIMIT', 'LOOP', 'NEW', 'NOT', 'NULL',
    'OLD', 'ON', 'OPEN', 'OR', 'ORDER', 'OUT', 'PRIMARY', 'PROCEDURE',
    'REFERENCES', 'REPEAT', 'RETURN', 'RETURNS', 'ROLLBACK', 'ROW', 'SELECT',
    'SET', 'SIGNAL', 'TABLE', 'THEN', 'TRIGGER', 'UNION', 'UNIQUE', 'UNTIL',
    'UPDATE', 'VALUES', 'VARCHAR', 'WHEN', 'WHERE', 'WHILE',
    // Gherkin
    'Given', 'When', 'Then', 'And',
  };

  static final _token = RegExp(
    [
      // Not the // of a URL, nor -- without the space SQL asks for.
      r'(?<comment>(?<!:)//.*|--\s.*|/\*[\s\S]*?\*/|<!--[\s\S]*?-->)',
      // An apostrophe inside a French word does not open a string.
      '(?<string>"(?:[^"\\\\\\n]|\\\\.)*"'
          "|(?<![\\p{L}\\d])'(?:[^'\\\\\\n]|\\\\.)*')",
      r'(?<variable>\$\w+|@\w+)',
      r'(?<number>\b\d+(?:\.\d+)?\b)',
      r'(?<word>[\p{L}_][\p{L}\d_]*)',
    ].join('|'),
    unicode: true,
  );

  List<CodeToken> tokenize(String code) {
    final tokens = <CodeToken>[];
    var last = 0;
    for (final m in _token.allMatches(code)) {
      final kind = _kind(m, called: code.startsWith('(', m.end));
      if (kind == TokenKind.plain) continue;
      if (m.start > last) {
        tokens.add((
          text: code.substring(last, m.start),
          kind: TokenKind.plain,
        ));
      }
      tokens.add((text: m[0]!, kind: kind));
      last = m.end;
    }
    if (last < code.length) {
      tokens.add((text: code.substring(last), kind: TokenKind.plain));
    }
    return tokens;
  }

  static TokenKind _kind(RegExpMatch m, {required bool called}) {
    if (m.namedGroup('comment') != null) return TokenKind.comment;
    if (m.namedGroup('string') != null) return TokenKind.string;
    if (m.namedGroup('variable') != null) return TokenKind.variable;
    if (m.namedGroup('number') != null) return TokenKind.number;
    if (_keywords.contains(m[0])) return TokenKind.keyword;
    return called ? TokenKind.call : TokenKind.plain;
  }
}
