import 'package:material_ui/material_ui.dart';

import '../domain/code_highlighter.dart';

/// Colors of code, readable on both themes.
abstract final class CodeColors {
  static const _light = {
    TokenKind.keyword: Color(0xFF8226B8),
    TokenKind.string: Color(0xFF1A6B34),
    TokenKind.comment: Color(0xFF6B5F57),
    TokenKind.number: Color(0xFFA33E00),
    TokenKind.variable: Color(0xFF1552AD),
    TokenKind.call: Color(0xFF8A4B00),
  };
  static const _dark = {
    TokenKind.keyword: Color(0xFFDDB0FF),
    TokenKind.string: Color(0xFF8FE3A5),
    TokenKind.comment: Color(0xFFBDB0A6),
    TokenKind.number: Color(0xFFFFB787),
    TokenKind.variable: Color(0xFF96C8FF),
    TokenKind.call: Color(0xFFFFD27A),
  };

  /// Null for plain code, which keeps the color of the text.
  static Color? of(TokenKind kind, Brightness brightness) =>
      (brightness == Brightness.light ? _light : _dark)[kind];

  /// [code] as colored spans.
  static List<TextSpan> spans(String code, Brightness brightness) => [
    for (final (:text, :kind) in const CodeHighlighter().tokenize(code))
      TextSpan(
        text: text,
        style: TextStyle(
          color: of(kind, brightness),
          fontStyle: kind == TokenKind.comment ? FontStyle.italic : null,
          fontWeight: kind == TokenKind.keyword ? FontWeight.w700 : null,
        ),
      ),
  ];
}

/// Monospace block for a code snippet, scrolling sideways on small screens.
class CodeBlock extends StatelessWidget {
  const CodeBlock(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableText.rich(
          TextSpan(children: CodeColors.spans(code, scheme.brightness)),
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}

/// Text with the two inline marks of the content pack: `**bold**` and
/// `` `code` ``. Anything else is shown as typed.
class MarkedText extends StatelessWidget {
  const MarkedText(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  static final _mark = RegExp(r'\*\*(.+?)\*\*|`([^`]+)`');

  static List<InlineSpan> spans(String text, Color codeBackground) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _mark.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(
        m.group(1) != null
            ? TextSpan(
                text: m.group(1),
                style: const TextStyle(fontWeight: FontWeight.w800),
              )
            : TextSpan(
                text: m.group(2),
                style: TextStyle(
                  fontFamily: 'monospace',
                  backgroundColor: codeBackground,
                ),
              ),
      );
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        style: style ?? theme.textTheme.bodyLarge,
        children: spans(text, theme.colorScheme.surfaceContainerHighest),
      ),
    );
  }
}
