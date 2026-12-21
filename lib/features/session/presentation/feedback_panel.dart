import 'package:material_ui/material_ui.dart';

import '../../../core/effects/fox_avatar.dart';
import '../../../core/theme.dart';
import '../../content/domain/exercise.dart';
import '../../content/presentation/content_widgets.dart';
import '../../lessons/presentation/review_sheet_button.dart';
import '../../reports/presentation/report_sheet.dart';

/// Says if the answer was right, explains, and moves on.
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    required this.correct,
    required this.xp,
    required this.exercise,
    required this.onContinue,
    super.key,
  });

  final bool correct;

  /// XP earned; 0 hides it.
  final int xp;

  /// The exercise just answered: its explanation is shown.
  final Exercise exercise;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final color = correct ? RevizzColors.success : RevizzColors.error;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) =>
          FractionalTranslation(translation: Offset(0, v), child: child),
      child: Container(
        color: color.withValues(alpha: 0.15),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  FoxAvatar(
                    mood: correct ? FoxMood.happy : FoxMood.sad,
                    size: 44,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      correct
                          ? (xp > 0 ? 'Bien vu ! +$xp XP' : 'Bien vu !')
                          : 'Pas tout à fait…',
                      style: TextStyle(
                        color: color,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  ReportButton(exercise),
                ],
              ),
              const SizedBox(height: 6),
              // Bounded, so that the button stays on screen even with a long
              // explanation or big system text.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.3,
                ),
                child: SingleChildScrollView(
                  child: MarkedText(
                    exercise.explanation,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              if (!correct)
                Align(
                  alignment: Alignment.centerLeft,
                  child: ReviewSheetButton(exercise),
                ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: color),
                onPressed: onContinue,
                child: const Text('Continuer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
