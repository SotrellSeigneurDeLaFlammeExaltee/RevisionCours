import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';

import '../../content/domain/case_study.dart';
import '../../content/presentation/content_widgets.dart';
import '../../feedback/domain/sound.dart';
import '../../insights/presentation/exam_screen.dart';
import '../../insights/presentation/report_widgets.dart';
import '../../session/presentation/exercise_views.dart';
import '../../session/presentation/feedback_panel.dart';

/// Plays a [CaseStudy]: the situation, then each step with its correction,
/// then a grade /20 like a mock exam.
class CaseScreen extends ConsumerStatefulWidget {
  const CaseScreen({required this.study, required this.color, super.key});

  final CaseStudy study;
  final Color color;

  @override
  ConsumerState<CaseScreen> createState() => _CaseScreenState();
}

class _CaseScreenState extends ConsumerState<CaseScreen> {
  final _views = ExerciseViewRegistry.defaults();
  final _results = <String, bool>{};
  final _clock = Stopwatch();

  /// -1 while the situation is shown.
  int _index = -1;
  bool? _lastCorrect;

  List<CaseStep> get _steps => widget.study.steps;

  void _start() {
    _clock.start();
    setState(() => _index = 0);
  }

  void _onAnswered(bool correct) {
    correct ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    ref.read(soundProvider).play(correct ? Sfx.correct : Sfx.wrong);
    setState(() {
      _lastCorrect = correct;
      _results.putIfAbsent(_steps[_index].exercise.id, () => correct);
    });
  }

  void _continue() {
    if (_index < _steps.length - 1) {
      setState(() {
        _index++;
        _lastCorrect = null;
      });
      return;
    }
    _clock.stop();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ExamResultScreen(
          title: widget.study.title,
          exercises: widget.study.exercises,
          results: _results,
          elapsed: _clock.elapsed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      _index < 0 ? _intro(context) : _step(context);

  Widget _intro(BuildContext context) {
    final theme = Theme.of(context);
    final notions = {for (final e in widget.study.exercises) e.notion};
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text('Cas pratique'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🧩', style: TextStyle(fontSize: 40)),
                const SizedBox(height: 8),
                Text(widget.study.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  '${_steps.length} étapes · noté sur 20 · corrigé à chaque étape',
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('La situation', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          MarkedText(widget.study.context),
          const SizedBox(height: 20),
          Text('Ce que tu vas mobiliser', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in notions) Chip(label: Text(shortNotion(n))),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: widget.color),
            onPressed: _start,
            child: const Text('Commencer'),
          ),
        ),
      ),
    );
  }

  Widget _step(BuildContext context) {
    final step = _steps[_index];
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text('Étape ${_index + 1} / ${_steps.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (_index + (_lastCorrect == null ? 0 : 1)) / _steps.length,
            color: widget.color,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(14),
            constraints: const BoxConstraints(maxHeight: 160),
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border(left: BorderSide(color: widget.color, width: 4)),
            ),
            child: SingleChildScrollView(
              child: MarkedText(step.brief, style: theme.textTheme.bodyMedium),
            ),
          ),
          Expanded(
            child: KeyedSubtree(
              key: ValueKey(_index),
              child: _views.build(step.exercise, _onAnswered),
            ),
          ),
        ],
      ),
      bottomNavigationBar: switch (_lastCorrect) {
        final correct? => FeedbackPanel(
          correct: correct,
          xp: 0,
          explanation: step.exercise.explanation,
          onContinue: _continue,
        ),
        null => null,
      },
    );
  }
}
