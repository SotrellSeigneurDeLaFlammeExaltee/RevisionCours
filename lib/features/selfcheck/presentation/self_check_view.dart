import 'package:material_ui/material_ui.dart';

import '../../content/presentation/content_widgets.dart';
import '../../session/presentation/exercise_views.dart';
import '../domain/self_check.dart';

/// Write first, then compare with the model and tick the checklist.
class SelfCheckView extends StatefulWidget {
  const SelfCheckView(this.exercise, {required this.onAnswered, super.key});

  final SelfCheckExercise exercise;
  final ValueChanged<bool> onAnswered;

  @override
  State<SelfCheckView> createState() => _SelfCheckViewState();
}

class _SelfCheckViewState extends State<SelfCheckView> {
  final _input = TextEditingController();
  final _ticked = <int>{};
  var _revealed = false;
  var _graded = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  bool get _drafted => _input.text.trim().length >= SelfCheckExercise.minDraft;

  void _grade() {
    if (_graded) return;
    setState(() => _graded = true);
    widget.onAnswered(widget.exercise.isCorrect(_ticked));
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final bold = const TextStyle(fontWeight: FontWeight.w800);
    return QuestionLayout(
      text: e.prompt,
      caption: 'Rédige, puis corrige-toi',
      diagram: e.diagram,
      code: e.code,
      answers: [
        if (!_revealed) ...[
          TextField(
            key: const ValueKey('self-check-input'),
            controller: _input,
            minLines: 5,
            maxLines: 12,
            maxLength: 2000,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontFamily: 'monospace', fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Ta version, sans regarder le corrigé',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          FilledButton(
            onPressed: _drafted ? () => setState(() => _revealed = true) : null,
            child: const Text('Voir le corrigé'),
          ),
        ] else ...[
          Text('Ta version', style: bold),
          CodeBlock(_input.text.trim()),
          Text('Un corrigé possible', style: bold),
          CodeBlock(e.model),
          Text('Coche ce que ta version contient vraiment :', style: bold),
          for (var i = 0; i < e.criteria.length; i++)
            CheckboxListTile(
              value: _ticked.contains(i),
              onChanged: _graded
                  ? null
                  : (on) => setState(
                      () => on == true ? _ticked.add(i) : _ticked.remove(i),
                    ),
              title: MarkedText(e.criteria[i]),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
          if (!_graded)
            FilledButton(onPressed: _grade, child: const Text('Valider')),
        ],
      ],
    );
  }
}
