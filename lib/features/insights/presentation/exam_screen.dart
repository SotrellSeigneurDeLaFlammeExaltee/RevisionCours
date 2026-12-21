import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../content/domain/exercise.dart';
import '../../content/presentation/content_widgets.dart';
import '../../lessons/presentation/review_sheet_button.dart';
import '../../feedback/domain/sound.dart';
import '../../progress/presentation/celebration_screen.dart';
import '../../session/presentation/exercise_views.dart';
import '../domain/insights.dart';
import 'report_widgets.dart';

/// A timed mock exam: no explanation until the end, then a grade /20.
class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({required this.title, required this.exercises, super.key});

  final String title;
  final List<Exercise> exercises;

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  final _views = ExerciseViewRegistry.defaults();
  final _results = <String, bool>{};
  late final Duration? _allowed = switch (_perQuestion) {
    final d? => d * widget.exercises.length,
    null => null,
  };
  late Duration _left = _allowed ?? Duration.zero;
  late final Duration? _perQuestion = ref.read(examTimePerQuestionProvider);
  final _clock = Stopwatch();
  Timer? _timer;
  bool _finished = false;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _clock.start();
    if (_allowed == null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left <= const Duration(seconds: 1)) return _finish();
      setState(() => _left -= const Duration(seconds: 1));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Exercise get _current => widget.exercises[_index];
  bool get _answered => _results.containsKey(_current.id);

  void _onAnswered(bool correct) =>
      setState(() => _results.putIfAbsent(_current.id, () => correct));

  void _next() {
    if (_index == widget.exercises.length - 1) return _finish();
    setState(() => _index++);
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    _clock.stop();
    // Unanswered questions count as wrong.
    final results = {
      for (final e in widget.exercises) e.id: _results[e.id] ?? false,
    };
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ExamResultScreen(
          title: widget.title,
          exercises: widget.exercises,
          results: results,
          elapsed: _clock.elapsed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _left.inMinutes;
    final seconds = (_left.inSeconds % 60).toString().padLeft(2, '0');
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text('Question ${_index + 1} / ${widget.exercises.length}'),
        actions: [
          if (_allowed != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '⏱ $minutes:$seconds',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: _left.inMinutes < 2 ? RevizzColors.error : null,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: KeyedSubtree(
        key: ValueKey(_index),
        child: _views.build(_current, _onAnswered),
      ),
      bottomNavigationBar: _answered
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: _next,
                  child: Text(
                    _index == widget.exercises.length - 1
                        ? 'Voir ma note'
                        : 'Question suivante',
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

/// Grade, time, then the correction of every missed question.
class ExamResultScreen extends ConsumerStatefulWidget {
  const ExamResultScreen({
    required this.title,
    required this.exercises,
    required this.results,
    required this.elapsed,
    super.key,
  });

  final String title;
  final List<Exercise> exercises;
  final Map<String, bool> results;
  final Duration elapsed;

  @override
  ConsumerState<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends ConsumerState<ExamResultScreen> {
  bool _saving = false;

  int get _right => widget.results.values.where((ok) => ok).length;

  @override
  void initState() {
    super.initState();
    ref.read(soundProvider).play(Sfx.complete);
  }

  Future<void> _done() async {
    if (_saving) return;
    setState(() => _saving = true);
    final outcome = await ref
        .read(sessionSaverProvider)
        .save(widget.results, 20 + 5 * _right);
    if (mounted) celebrateOrClose(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.exercises.length;
    final grade = MockExam.grade(_right, total);
    final missed = [
      for (final e in widget.exercises)
        if (widget.results[e.id] != true) e,
    ];
    return LeaveBySaving(
      onLeave: _done,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(widget.title),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Text(
                '${grade.toString().replaceAll('.0', '').replaceAll('.', ',')} / 20',
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: grade >= 10
                      ? RevizzColors.success
                      : RevizzColors.error,
                ),
              ),
            ),
            Center(
              child: Text(
                '$_right bonnes réponses sur $total · '
                '${widget.elapsed.inMinutes} min ${widget.elapsed.inSeconds % 60} s',
              ),
            ),
            const SizedBox(height: 20),
            ReportCard(SessionReport.of(widget.exercises, widget.results)),
            if (missed.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('Corrections', style: theme.textTheme.titleLarge),
              for (final e in missed)
                Card(
                  margin: const EdgeInsets.only(top: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shortNotion(e.notion),
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        MarkedText(
                          e.text,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        MarkedText(
                          e.explanation,
                          style: theme.textTheme.bodyMedium,
                        ),
                        ReviewSheetButton(e),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: _saving ? null : _done,
              child: const Text('Terminer'),
            ),
          ),
        ),
      ),
    );
  }
}
