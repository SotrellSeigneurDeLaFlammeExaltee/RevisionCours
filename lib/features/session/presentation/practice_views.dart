import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../content/domain/exercise.dart';
import '../../content/presentation/content_widgets.dart';
import 'exercise_views.dart';
import 'order_view.dart';

/// Fill the blanks of a code from a bank of words, then check.
class FillBlankView extends StatefulWidget {
  const FillBlankView(this.exercise, {required this.onAnswered, super.key});

  final FillBlankExercise exercise;
  final ValueChanged<bool> onAnswered;

  @override
  State<FillBlankView> createState() => _FillBlankViewState();
}

class _FillBlankViewState extends State<FillBlankView> {
  late final List<String> _bank = [
    ...widget.exercise.answers,
    ...widget.exercise.distractors,
  ]..shuffle(Random());
  final _picked = <int>[];
  bool? _correct;

  int get _blanks => widget.exercise.answers.length;

  void _pick(int index) {
    if (_correct != null || _picked.length == _blanks) return;
    setState(() => _picked.add(index));
  }

  void _undo() {
    if (_correct != null || _picked.isEmpty) return;
    setState(_picked.removeLast);
  }

  void _check() {
    final correct = widget.exercise.isCorrect([
      for (final i in _picked) _bank[i],
    ]);
    setState(() => _correct = correct);
    widget.onAnswered(correct);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final done = _correct != null;
    return QuestionLayout(
      text: e.prompt,
      caption: 'Complète les trous',
      diagram: e.diagram,
      code: e.code,
      answers: [
        CodeBlock(e.fill([for (final i in _picked) _bank[i]])),
        if (!done) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _bank.length; i++)
                if (!_picked.contains(i))
                  ActionChip(
                    label: Text(
                      _bank[i],
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                    onPressed: () => _pick(i),
                  ),
            ],
          ),
          Row(
            children: [
              TextButton.icon(
                onPressed: _picked.isEmpty ? null : _undo,
                icon: const Icon(Icons.backspace_outlined),
                label: const Text('Effacer'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _picked.length == _blanks ? _check : null,
                  child: const Text('Valider'),
                ),
              ),
            ],
          ),
        ],
        if (_correct == false) ...[
          const Text(
            'La solution :',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          CodeBlock(e.fill(e.answers)),
        ],
      ],
    );
  }
}

/// Tap the faulty line of a code.
class FindBugView extends StatefulWidget {
  const FindBugView(this.exercise, {required this.onAnswered, super.key});

  final FindBugExercise exercise;
  final ValueChanged<bool> onAnswered;

  @override
  State<FindBugView> createState() => _FindBugViewState();
}

class _FindBugViewState extends State<FindBugView> {
  int? _picked;

  void _pick(int index) {
    if (_picked != null) return;
    setState(() => _picked = index);
    widget.onAnswered(widget.exercise.isCorrect(index));
  }

  AnswerState _stateOf(int i) {
    if (_picked == null) return AnswerState.faded;
    if (i == widget.exercise.bugIndex) return AnswerState.right;
    return i == _picked ? AnswerState.wrong : AnswerState.faded;
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return QuestionLayout(
      text: e.prompt,
      caption: 'Trouve la ligne fautive',
      diagram: e.diagram,
      code: e.code,
      answers: [
        for (var i = 0; i < e.lines.length; i++)
          OrderLine(
            label: e.lines[i],
            number: _picked == null ? null : i + 1,
            state: _stateOf(i),
            onTap: () => _pick(i),
          ),
      ],
    );
  }
}

/// Type a short answer: a value, a keyword, the output of a code.
class ShortAnswerView extends StatefulWidget {
  const ShortAnswerView(this.exercise, {required this.onAnswered, super.key});

  final ShortAnswerExercise exercise;
  final ValueChanged<bool> onAnswered;

  @override
  State<ShortAnswerView> createState() => _ShortAnswerViewState();
}

class _ShortAnswerViewState extends State<ShortAnswerView> {
  final _input = TextEditingController();
  bool? _correct;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _check() {
    if (_correct != null || _input.text.trim().isEmpty) return;
    final correct = widget.exercise.isCorrect(_input.text);
    setState(() => _correct = correct);
    widget.onAnswered(correct);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final color = switch (_correct) {
      true => RevizzColors.success,
      false => RevizzColors.error,
      null => RevizzColors.fox,
    };
    return QuestionLayout(
      text: e.question,
      caption: 'Réponds',
      diagram: e.diagram,
      code: e.code,
      answers: [
        TextField(
          controller: _input,
          enabled: _correct == null,
          autocorrect: false,
          enableSuggestions: false,
          maxLength: 120,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _check(),
          onChanged: (_) => setState(() {}),
          style: const TextStyle(fontFamily: 'monospace', fontSize: 18),
          decoration: InputDecoration(
            hintText: 'Ta réponse',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: color, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: color, width: 2),
            ),
          ),
        ),
        if (_correct == null)
          FilledButton(
            onPressed: _input.text.trim().isEmpty ? null : _check,
            child: const Text('Valider'),
          ),
        if (_correct == false)
          MarkedText('Réponse attendue : `${e.answers.first}`'),
      ],
    );
  }
}

/// Match each item on the left with its partner on the right.
///
/// Right only if every pair is found without a mistake.
class MatchView extends StatefulWidget {
  const MatchView(this.exercise, {required this.onAnswered, super.key});

  final MatchExercise exercise;
  final ValueChanged<bool> onAnswered;

  @override
  State<MatchView> createState() => _MatchViewState();
}

class _MatchViewState extends State<MatchView> {
  late final List<int> _left = _shuffled();
  late final List<int> _right = _shuffled();
  final _matchedLeft = <int>{};
  final _matchedRight = <int>{};
  int? _selected;
  int? _wrongRight;
  var _mistakes = 0;

  List<int> _shuffled() =>
      List.generate(widget.exercise.pairs.length, (i) => i)..shuffle(Random());

  bool get _done => _matchedLeft.length == widget.exercise.pairs.length;

  void _selectLeft(int i) {
    if (_done || _matchedLeft.contains(i)) return;
    setState(() {
      _selected = i;
      _wrongRight = null;
    });
  }

  void _selectRight(int j) {
    final left = _selected;
    if (_done || left == null || _matchedRight.contains(j)) return;
    setState(() {
      if (widget.exercise.matches(left, j)) {
        _matchedLeft.add(left);
        _matchedRight.add(j);
        _selected = null;
        _wrongRight = null;
      } else {
        _mistakes++;
        _wrongRight = j;
      }
    });
    if (_done) widget.onAnswered(_mistakes == 0);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return QuestionLayout(
      text: e.prompt,
      caption: 'Associe les paires',
      diagram: e.diagram,
      code: e.code,
      answers: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  for (final i in _left)
                    _MatchTile(
                      label: e.pairs[i].$1,
                      state: _matchedLeft.contains(i)
                          ? AnswerState.right
                          : _selected == i
                          ? AnswerState.idle
                          : AnswerState.faded,
                      selected: _selected == i,
                      onTap: () => _selectLeft(i),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                children: [
                  for (final j in _right)
                    _MatchTile(
                      label: e.pairs[j].$2,
                      state: _matchedRight.contains(j)
                          ? AnswerState.right
                          : _wrongRight == j
                          ? AnswerState.wrong
                          : AnswerState.faded,
                      selected: false,
                      onTap: () => _selectRight(j),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (_done && _mistakes > 0)
          Text(
            _mistakes == 1
                ? '1 erreur en chemin.'
                : '$_mistakes erreurs en chemin.',
          ),
      ],
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.label,
    required this.state,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final AnswerState state;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) {
      AnswerState.right => RevizzColors.success,
      AnswerState.wrong => RevizzColors.error,
      AnswerState.idle => RevizzColors.fox,
      AnswerState.faded => scheme.outlineVariant,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: state == AnswerState.faded
            ? scheme.surfaceContainerLow
            : color.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: color, width: selected ? 3 : 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: state == AnswerState.right ? null : onTap,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.all(12),
            alignment: Alignment.centerLeft,
            child: MarkedText(label, style: const TextStyle(fontSize: 15)),
          ),
        ),
      ),
    );
  }
}
