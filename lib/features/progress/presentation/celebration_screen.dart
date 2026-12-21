import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/effects/confetti.dart';
import '../../../core/effects/count_up.dart';
import '../../../core/effects/flame.dart';
import '../../../core/effects/fox_avatar.dart';
import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../feedback/domain/sound.dart';
import '../domain/engagement.dart';
import '../domain/week.dart';
import 'engagement_widgets.dart';

/// After a session that changed something: streak, level, goal, badges.
class CelebrationScreen extends ConsumerStatefulWidget {
  const CelebrationScreen(this.outcome, {super.key});

  final SessionOutcome outcome;

  @override
  ConsumerState<CelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends ConsumerState<CelebrationScreen> {
  @override
  void initState() {
    super.initState();
    final o = widget.outcome;
    HapticFeedback.mediumImpact();
    ref
        .read(soundProvider)
        .play(o.levelUp || o.badges.isNotEmpty ? Sfx.levelUp : Sfx.streak);
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.outcome;
    final theme = Theme.of(context);
    final tierUp =
        o.streakUp &&
        FlameTier.of(o.after.streak) != FlameTier.of(o.before.streak);
    return Scaffold(
      body: Confetti(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      const SizedBox(height: 12),
                      const Center(
                        child: FoxAvatar(mood: FoxMood.proud, size: 140),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          _headline(o),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (o.streakUp)
                        _Highlight(
                          leading: Flame(streak: o.after.streak, size: 52),
                          title: CountUp(
                            o.after.streak,
                            from: o.before.streak,
                            suffix: o.after.streak > 1 ? ' jours' : ' jour',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          detail: tierUp
                              ? 'Ta flamme change de couleur !'
                              : 'de suite. Reviens demain pour la nourrir.',
                        ),
                      if (o.levelUp)
                        _Highlight(
                          leading: const IconBubble(
                            color: RevizzColors.gold,
                            size: 52,
                            child: Text('⭐', style: TextStyle(fontSize: 28)),
                          ),
                          title: Text(
                            'Niveau ${o.after.level}',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          detail: 'Tu passes au niveau supérieur.',
                        ),
                      if (o.goalReached)
                        _Highlight(
                          leading: const IconBubble(
                            color: RevizzColors.success,
                            size: 52,
                            child: Icon(
                              Icons.check_rounded,
                              color: RevizzColors.success,
                              size: 32,
                            ),
                          ),
                          title: CountUp(
                            o.xpAfter,
                            from: o.xpBefore,
                            suffix: ' XP',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          detail: 'Objectif du jour atteint (${o.goal} XP).',
                        ),
                      if (o.challengeWon)
                        const _Highlight(
                          leading: IconBubble(
                            color: RevizzColors.fox,
                            size: 52,
                            child: Text('🚩', style: TextStyle(fontSize: 28)),
                          ),
                          title: Text(
                            '+${WeeklyChallenge.reward} XP',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          detail: 'Défi de la semaine relevé !',
                        ),
                      if (o.badges.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SectionTitle(
                          o.badges.length > 1
                              ? 'Nouveaux badges'
                              : 'Nouveau badge',
                        ),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final b in o.badges)
                              SizedBox(
                                width: 104,
                                height: 126,
                                child: BadgeTile(
                                  b,
                                  const BadgeStats(),
                                  isNew: true,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Continuer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _headline(SessionOutcome o) {
    if (o.levelUp) return 'Niveau supérieur !';
    if (o.after.streak > 1 && o.streakUp) return 'Ta flamme grandit !';
    if (o.streakUp) return 'Flamme allumée !';
    if (o.challengeWon) return 'Défi relevé !';
    if (o.goalReached) return 'Objectif atteint !';
    return 'Bien joué !';
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.leading,
    required this.title,
    required this.detail,
  });

  final Widget leading;
  final Widget title;
  final String detail;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 600),
    curve: Curves.easeOutBack,
    builder: (context, v, child) => Opacity(
      opacity: v.clamp(0, 1),
      child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: child),
    ),
    child: Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [title, Text(detail)],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Shows the celebration when the session earned one, else just closes.
void celebrateOrClose(BuildContext context, SessionOutcome o) {
  final nav = Navigator.of(context);
  if (o.notable) {
    nav.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => CelebrationScreen(o)),
    );
  } else {
    nav.pop();
  }
}
