import 'package:material_ui/material_ui.dart';

import '../../../core/effects/fox_avatar.dart';
import '../../../core/theme.dart';

/// Says if the answer was right, explains, and moves on.
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    required this.correct,
    required this.xp,
    required this.explanation,
    required this.onContinue,
    this.onReview,
    super.key,
  });

  final bool correct;

  /// XP earned; 0 hides it.
  final int xp;
  final String explanation;
  final VoidCallback onContinue;

  /// Opens the sheet of the notion; shown after a wrong answer only.
  final VoidCallback? onReview;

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
                ],
              ),
              const SizedBox(height: 6),
              Text(explanation),
              if (!correct && onReview != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onReview,
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Revoir la fiche'),
                  ),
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
