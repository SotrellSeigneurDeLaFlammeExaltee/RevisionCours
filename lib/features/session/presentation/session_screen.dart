import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../content/domain/exercise.dart';
import '../domain/session.dart';
import 'exercise_views.dart';
import 'result_screen.dart';

/// Plays a [Session] exercise by exercise, with instant feedback.
class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen({required this.exercises, super.key});

  final List<Exercise> exercises;

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  final _views = ExerciseViewRegistry.defaults();
  late final Session _session = Session(widget.exercises);
  bool? _lastCorrect;
  int _lastXp = 0;
  int _turn = 0;

  void _onAnswered(bool correct) {
    correct ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    setState(() {
      _lastCorrect = correct;
      _lastXp = _session.answer(correct: correct);
    });
  }

  void _continue() {
    _session.next();
    if (_session.isOver) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => ResultScreen(_session)),
      );
      return;
    }
    setState(() {
      _lastCorrect = null;
      _turn++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final exercise = _session.current;
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: _ProgressBar(_session.progress),
        actions: [_ComboBadge(_session.combo)],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => SlideTransition(
          position: Tween(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
        child: KeyedSubtree(
          key: ValueKey(_turn),
          child: _views.build(exercise, _onAnswered),
        ),
      ),
      bottomNavigationBar: _lastCorrect == null
          ? null
          : _FeedbackPanel(
              correct: _lastCorrect!,
              xp: _lastXp,
              explanation: exercise.explanation,
              onContinue: _continue,
            ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar(this.value);

  final double value;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: value),
    duration: const Duration(milliseconds: 400),
    curve: Curves.easeOutBack,
    builder: (context, v, _) => ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(value: v.clamp(0, 1), minHeight: 14),
    ),
  );
}

class _ComboBadge extends StatelessWidget {
  const _ComboBadge(this.combo);

  final int combo;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: combo >= 3 ? 1 : 0,
    duration: const Duration(milliseconds: 300),
    curve: Curves.elasticOut,
    child: Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Text(
        '🔥 x$combo',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: RevizzColors.flame,
        ),
      ),
    ),
  );
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    required this.correct,
    required this.xp,
    required this.explanation,
    required this.onContinue,
  });

  final bool correct;
  final int xp;
  final String explanation;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final color = correct ? RevizzColors.success : RevizzColors.error;
    return Container(
      color: color.withValues(alpha: 0.15),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              correct ? 'Bien vu ! +$xp XP' : 'Pas tout à fait…',
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(explanation),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: color),
              onPressed: onContinue,
              child: const Text('Continuer'),
            ),
          ],
        ),
      ),
    );
  }
}
