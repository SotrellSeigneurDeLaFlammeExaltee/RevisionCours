import 'package:material_ui/material_ui.dart';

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
        child: SelectableText(
          code,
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
