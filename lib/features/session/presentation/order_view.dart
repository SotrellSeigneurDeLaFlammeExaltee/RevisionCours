import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../content/domain/exercise.dart';
import '../../content/presentation/content_widgets.dart';
import 'exercise_views.dart';

/// Tap the lines in the right order, then check.
class OrderView extends StatefulWidget {
  const OrderView(this.exercise, {required this.onAnswered, super.key});

  final OrderExercise exercise;
  final ValueChanged<bool> onAnswered;

  @override
  State<OrderView> createState() => _OrderViewState();
}

class _OrderViewState extends State<OrderView> {
  late final List<int> _shuffled = _shuffle(widget.exercise.lines.length);
  final _picked = <int>[];
  bool? _correct;

  List<String> get _lines => widget.exercise.lines;

  /// Shuffles, never leaving the lines already in order.
  static List<int> _shuffle(int n) {
    final order = List.generate(n, (i) => i);
    final random = Random();
    do {
      order.shuffle(random);
    } while (List.generate(n, (i) => i).join() == order.join());
    return order;
  }

  void _toggle(int index) {
    if (_correct != null) return;
    setState(() {
      if (!_picked.remove(index)) _picked.add(index);
    });
  }

  void _check() {
    final correct = widget.exercise.isCorrect([
      for (final i in _picked) _lines[i],
    ]);
    setState(() => _correct = correct);
    widget.onAnswered(correct);
  }

  @override
  Widget build(BuildContext context) {
    final done = _correct != null;
    return QuestionLayout(
      text: widget.exercise.prompt,
      caption: 'Remets dans l\'ordre',
      diagram: widget.exercise.diagram,
      code: widget.exercise.code,
      answers: [
        for (var slot = 0; slot < _picked.length; slot++)
          OrderLine(
            label: _lines[_picked[slot]],
            number: slot + 1,
            state: !done
                ? AnswerState.idle
                : _lines[_picked[slot]] == _lines[slot]
                ? AnswerState.right
                : AnswerState.wrong,
            onTap: () => _toggle(_picked[slot]),
          ),
        if (!done && _picked.length < _lines.length) ...[
          if (_picked.isNotEmpty) const Divider(height: 24),
          for (final i in _shuffled)
            if (!_picked.contains(i))
              OrderLine(
                label: _lines[i],
                state: AnswerState.faded,
                onTap: () => _toggle(i),
              ),
        ],
        if (!done && _picked.length == _lines.length)
          FilledButton(onPressed: _check, child: const Text('Valider')),
        if (_correct == false) ...[
          const SizedBox(height: 8),
          const Text(
            'Le bon ordre :',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          CodeBlock(_lines.join('\n')),
        ],
      ],
    );
  }
}

/// One line of an [OrderView]: numbered once placed, faded while waiting.
class OrderLine extends StatelessWidget {
  const OrderLine({
    required this.label,
    required this.state,
    required this.onTap,
    this.number,
    super.key,
  });

  final String label;
  final AnswerState state;
  final VoidCallback onTap;
  final int? number;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) {
      AnswerState.right => RevizzColors.success,
      AnswerState.wrong => RevizzColors.error,
      AnswerState.idle => RevizzColors.fox,
      AnswerState.faded => scheme.outlineVariant,
    };
    return Material(
      color: number == null
          ? scheme.surfaceContainerLow
          : color.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  number?.toString() ?? '·',
                  style: TextStyle(fontWeight: FontWeight.w900, color: color),
                ),
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: CodeColors.spans(label, scheme.brightness),
                  ),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
