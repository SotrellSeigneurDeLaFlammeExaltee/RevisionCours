import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../content/domain/exercise.dart';
import '../../content/presentation/content_widgets.dart';
import '../../diagrams/presentation/diagrams.dart';
import '../../selfcheck/domain/self_check.dart';
import '../../selfcheck/presentation/self_check_view.dart';
import '../../sql/domain/sql.dart';
import '../../sql/presentation/sql_query_view.dart';
import 'order_view.dart';
import 'practice_views.dart';

typedef ExerciseViewBuilder = Widget Function(
  Exercise exercise,
  ValueChanged<bool> onAnswered,
);

/// Maps each kind of exercise to the widget that plays it.
///
/// A new kind of exercise adds one entry here, nothing else changes.
class ExerciseViewRegistry {
  ExerciseViewRegistry(this._builders);

  ExerciseViewRegistry.defaults()
    : this({
        McqExercise: (e, done) => McqView(e as McqExercise, onAnswered: done),
        TrueFalseExercise: (e, done) =>
            TrueFalseView(e as TrueFalseExercise, onAnswered: done),
        OrderExercise: (e, done) =>
            OrderView(e as OrderExercise, onAnswered: done),
        FillBlankExercise: (e, done) =>
            FillBlankView(e as FillBlankExercise, onAnswered: done),
        FindBugExercise: (e, done) =>
            FindBugView(e as FindBugExercise, onAnswered: done),
        ShortAnswerExercise: (e, done) =>
            ShortAnswerView(e as ShortAnswerExercise, onAnswered: done),
        MatchExercise: (e, done) =>
            MatchView(e as MatchExercise, onAnswered: done),
        SqlQueryExercise: (e, done) =>
            SqlQueryView(e as SqlQueryExercise, onAnswered: done),
        SelfCheckExercise: (e, done) =>
            SelfCheckView(e as SelfCheckExercise, onAnswered: done),
      });

  final Map<Type, ExerciseViewBuilder> _builders;

  Widget build(Exercise exercise, ValueChanged<bool> onAnswered) {
    final builder = _builders[exercise.runtimeType];
    if (builder == null) {
      throw StateError('Aucun affichage pour ${exercise.runtimeType}');
    }
    return builder(exercise, onAnswered);
  }
}

class McqView extends StatefulWidget {
  const McqView(this.exercise, {required this.onAnswered, super.key});

  final McqExercise exercise;
  final ValueChanged<bool> onAnswered;

  @override
  State<McqView> createState() => _McqViewState();
}

class _McqViewState extends State<McqView> {
  /// Choices are shown in a random order, so the answer's position
  /// in the pack never becomes a clue.
  late final List<int> _order = List.generate(
    widget.exercise.choices.length,
    (i) => i,
  )..shuffle(Random());
  int? _picked;

  void _pick(int index) {
    if (_picked != null) return;
    setState(() => _picked = index);
    widget.onAnswered(widget.exercise.isCorrect(index));
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return QuestionLayout(
      text: e.question,
      diagram: e.diagram,
      code: e.code,
      answers: [
        for (final i in _order)
          AnswerTile(
            label: e.choices[i],
            state: _stateOf(i),
            onTap: () => _pick(i),
          ),
      ],
    );
  }

  AnswerState _stateOf(int i) {
    if (_picked == null) return AnswerState.idle;
    if (i == widget.exercise.answerIndex) return AnswerState.right;
    return i == _picked ? AnswerState.wrong : AnswerState.faded;
  }
}

class TrueFalseView extends StatefulWidget {
  const TrueFalseView(this.exercise, {required this.onAnswered, super.key});

  final TrueFalseExercise exercise;
  final ValueChanged<bool> onAnswered;

  @override
  State<TrueFalseView> createState() => _TrueFalseViewState();
}

class _TrueFalseViewState extends State<TrueFalseView> {
  bool? _picked;

  void _pick(bool value) {
    if (_picked != null) return;
    setState(() => _picked = value);
    widget.onAnswered(widget.exercise.isCorrect(value));
  }

  @override
  Widget build(BuildContext context) => QuestionLayout(
    text: widget.exercise.statement,
    diagram: widget.exercise.diagram,
    code: widget.exercise.code,
    caption: 'Vrai ou faux ?',
    answers: [
      for (final value in [true, false])
        AnswerTile(
          label: value ? 'Vrai' : 'Faux',
          state: _stateOf(value),
          onTap: () => _pick(value),
        ),
    ],
  );

  AnswerState _stateOf(bool value) {
    if (_picked == null) return AnswerState.idle;
    if (value == widget.exercise.answer) return AnswerState.right;
    return value == _picked ? AnswerState.wrong : AnswerState.faded;
  }
}

class QuestionLayout extends StatelessWidget {
  const QuestionLayout({
    required this.text,
    required this.answers,
    this.caption,
    this.diagram,
    this.code,
    super.key,
  });

  final String text;
  final String? diagram;
  final String? code;
  final String? caption;
  final List<Widget> answers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (DiagramRegistry.defaults.knows(diagram)) ...[
          DiagramRegistry.defaults.build(context, diagram),
          const SizedBox(height: 16),
        ],
        if (caption != null)
          Text(
            caption!,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        const SizedBox(height: 8),
        MarkedText(text, style: theme.textTheme.titleLarge),
        if (code != null) ...[const SizedBox(height: 14), CodeBlock(code!)],
        const SizedBox(height: 24),
        for (final a in answers)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: a),
      ],
    );
  }
}

enum AnswerState { idle, right, wrong, faded }

class AnswerTile extends StatelessWidget {
  const AnswerTile({
    required this.label,
    required this.state,
    required this.onTap,
    super.key,
  });

  final String label;
  final AnswerState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) {
      AnswerState.right => RevizzColors.success,
      AnswerState.wrong => RevizzColors.error,
      _ => scheme.outlineVariant,
    };
    return AnimatedScale(
      scale: state == AnswerState.right ? 1.03 : 1,
      duration: const Duration(milliseconds: 180),
      child: AnimatedOpacity(
        opacity: state == AnswerState.faded ? 0.45 : 1,
        duration: const Duration(milliseconds: 180),
        child: Material(
          color: state == AnswerState.idle
              ? scheme.surfaceContainerLow
              : color.withValues(alpha: 0.15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: color, width: 2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: state == AnswerState.idle ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: MarkedText(label, style: const TextStyle(fontSize: 17)),
            ),
          ),
        ),
      ),
    );
  }
}
