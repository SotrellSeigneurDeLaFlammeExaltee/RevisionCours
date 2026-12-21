import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/effects/flame.dart';
import '../../../core/effects/goal_ring.dart';
import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../domain/engagement.dart';
import '../domain/progress.dart';
import '../domain/week.dart';

/// The daily goal ring and the last seven days, side by side.
class DayCard extends ConsumerWidget {
  const DayCard(this.progress, {super.key});

  final Progress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const rules = ProgressRules();
    final now = ref.watch(clockProvider)();
    final goal = ref.watch(prefsProvider).value?.dailyGoal ?? 50;
    final xp = rules.xpToday(progress, now);
    final done = xp >= goal;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            GoalRing(
              value: xp / goal,
              color: done ? RevizzColors.success : RevizzColors.fox,
              child: done
                  ? const Icon(
                      Icons.check_rounded,
                      color: RevizzColors.success,
                      size: 34,
                    )
                  : Text(
                      '${(100 * xp / goal).round()} %',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    done ? 'Objectif du jour atteint' : 'Objectif du jour',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    done ? '$xp XP aujourd\'hui' : '$xp / $goal XP',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  WeekStrip(progress, now: now),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The challenge of the week, and the race against last week.
class WeekCard extends ConsumerWidget {
  const WeekCard(this.progress, {super.key});

  final Progress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final goal = ref.watch(prefsProvider).value?.dailyGoal ?? 50;
    final challenge = WeeklyChallenge.of(now, dailyGoal: goal);
    final won = Week.of(now).tally(progress).challengeWon;
    final value = won ? challenge.target : challenge.value(progress, now);
    final race = GhostRace.of(progress, now);
    final left = 8 - now.weekday;
    final small = Theme.of(context).textTheme.bodySmall;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBubble(
                  color: won ? RevizzColors.success : RevizzColors.fox,
                  size: 44,
                  child: Text(
                    won ? '🚩' : challenge.emoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Défi de la semaine', style: small),
                      Text(
                        challenge.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: value / challenge.target,
                minHeight: 10,
                color: won ? RevizzColors.success : RevizzColors.fox,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              won
                  ? 'Relevé ! +${WeeklyChallenge.reward} XP. '
                        'Nouveau défi lundi.'
                  : '$value / ${challenge.target} · '
                        '+${WeeklyChallenge.reward} XP à gagner · '
                        '${left == 1 ? 'dernier jour' : 'encore $left jours'}',
              style: small,
            ),
            if (race != null) ...[
              const Divider(height: 28),
              Text(
                race.ahead
                    ? 'Tu devances ton toi de la semaine dernière 🏁'
                    : 'Ton toi de la semaine dernière a '
                          '${race.ghost - race.mine} XP d\'avance',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              _RaceBar(
                label: 'Toi',
                xp: race.mine,
                race: race,
                color: RevizzColors.flame,
              ),
              const SizedBox(height: 6),
              _RaceBar(
                label: 'Avant',
                xp: race.ghost,
                race: race,
                color: Theme.of(context).colorScheme.outline,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RaceBar extends StatelessWidget {
  const _RaceBar({
    required this.label,
    required this.xp,
    required this.race,
    required this.color,
  });

  final String label;
  final int xp;
  final GhostRace race;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final longest = race.ahead ? race.mine : race.ghost;
    return Row(
      children: [
        SizedBox(width: 48, child: Text(label)),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: longest == 0 ? 0 : xp / longest,
              minHeight: 10,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text('$xp XP', style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }
}

/// Seven small flames: one per day, lit when a session was done.
class WeekStrip extends StatelessWidget {
  const WeekStrip(this.progress, {required this.now, super.key});

  final Progress progress;
  final DateTime now;

  static const _letters = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    const rules = ProgressRules();
    // By calendar day, not by 24 hours, for the days the clocks change.
    DateTime daysAgo(int n) => DateTime(now.year, now.month, now.day - n);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 6; i >= 0; i--)
          _Day(
            letter: _letters[daysAgo(i).weekday - 1],
            active: rules.wasActive(progress, daysAgo(i)),
            today: i == 0,
            streak: progress.streak,
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.letter,
    required this.active,
    required this.today,
    required this.streak,
  });

  final String letter;
  final bool active;
  final bool today;
  final int streak;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Flame(streak: streak, lit: active, size: 22),
      Text(
        letter,
        style: TextStyle(
          fontSize: 11,
          fontWeight: today ? FontWeight.w900 : FontWeight.w600,
          color: today ? RevizzColors.flame : null,
        ),
      ),
    ],
  );
}

/// A broken streak that today's sessions can still bring back.
class RepairBanner extends StatelessWidget {
  const RepairBanner({required this.repair, required this.onStart, super.key});

  final StreakRepair repair;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: Colors.blue.withValues(alpha: 0.14),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Flame(streak: repair.streak, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ta série de ${plural(repair.streak, 'jour')} '
                  'peut revenir',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'Encore ${plural(repair.sessionsLeft, 'session')} '
                  'aujourd\'hui pour la réparer.',
                ),
              ],
            ),
          ),
          IconButton.filled(
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded),
            tooltip: 'Réparer ma série',
          ),
        ],
      ),
    ),
  );
}

/// Every badge: unlocked ones in color, locked ones with their progress.
class BadgesGrid extends StatelessWidget {
  const BadgesGrid(this.stats, {super.key});

  final BadgeStats stats;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 3,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 10,
    crossAxisSpacing: 10,
    childAspectRatio: 0.82,
    children: [for (final a in Achievements.all) BadgeTile(a, stats)],
  );
}

class BadgeTile extends StatelessWidget {
  const BadgeTile(this.badge, this.stats, {this.isNew = false, super.key});

  final Achievement badge;
  final BadgeStats stats;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final unlocked = isNew || badge.unlocked(stats);
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: badge.description,
      child: Card(
        margin: EdgeInsets.zero,
        color: unlocked ? null : scheme.surfaceContainerHigh,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: unlocked
                      ? const LinearGradient(
                          colors: [RevizzColors.gold, RevizzColors.fox],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: unlocked ? null : scheme.outlineVariant,
                ),
                child: Opacity(
                  opacity: unlocked ? 1 : 0.35,
                  child: Text(
                    badge.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                badge.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              if (unlocked)
                Text(
                  badge.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                )
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: badge.progress(stats),
                    minHeight: 6,
                    color: RevizzColors.fox,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The daily goal, chosen by the user (a commitment they want to keep).
class GoalPicker extends ConsumerWidget {
  const GoalPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final MapEntry(key: xp, value: label) in AppPrefs.goals.entries)
          ChoiceChip(
            label: Text('$label · $xp XP'),
            selected: prefs.dailyGoal == xp,
            onSelected: (_) => ref
                .read(prefsProvider.notifier)
                .save(prefs.copyWith(dailyGoal: xp)),
          ),
      ],
    );
  }
}
