import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/effects/shake.dart';
import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../feedback/domain/sound.dart';
import '../domain/session.dart';
import 'exercise_views.dart';
import 'feedback_panel.dart';
import 'result_screen.dart';

/// Plays a [Session] exercise by exercise, with instant feedback.
class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen(this.session, {super.key});

  /// New, or resumed where it was left.
  final Session session;

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  final _views = ExerciseViewRegistry.defaults();
  bool? _lastCorrect;
  int _lastXp = 0;
  int _turn = 0;
  int _mistakes = 0;

  /// Combos that get their own sound.
  static const _comboSteps = {3, 5, 10, 15, 20};

  void _onAnswered(bool correct) {
    correct ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    setState(() {
      _lastCorrect = correct;
      _lastXp = widget.session.answer(correct: correct);
      if (!correct) _mistakes++;
    });
    ref
        .read(soundProvider)
        .play(
          !correct
              ? Sfx.wrong
              : _comboSteps.contains(widget.session.combo)
              ? Sfx.combo
              : Sfx.correct,
        );
  }

  void _continue() {
    widget.session.next();
    // Saved at each step: leaving, or the system closing the app, loses
    // nothing.
    ref.read(pausedSessionProvider.notifier).keep(widget.session);
    if (widget.session.isOver) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => ResultScreen(widget.session)),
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
    final exercise = widget.session.current;
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: _ProgressBar(widget.session.progress),
        actions: [_ComboBadge(widget.session.combo)],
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
          child: Shake(
            trigger: _mistakes,
            child: _views.build(exercise, _onAnswered),
          ),
        ),
      ),
      bottomNavigationBar: _lastCorrect == null
          ? null
          : FeedbackPanel(
              correct: _lastCorrect!,
              xp: _lastXp,
              exercise: exercise,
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
