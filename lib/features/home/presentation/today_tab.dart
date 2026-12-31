import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:material_ui/material_ui.dart';

import '../../../core/effects/flame.dart';
import '../../../core/effects/fox_avatar.dart';
import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../app_update/presentation/update_card.dart';
import '../../content/domain/content_pack.dart';
import '../../content/domain/lesson.dart';
import '../../insights/domain/insights.dart';
import '../../insights/presentation/report_widgets.dart';
import '../../progress/domain/progress.dart';
import '../../progress/presentation/engagement_widgets.dart';
import '../../review/domain/memory.dart';
import '../../session/domain/paused_session.dart';
import 'launcher.dart';

/// First tab: the flame, today's session and a few suggestions.
class TodayTab extends ConsumerWidget {
  const TodayTab({
    required this.progress,
    required this.pack,
    required this.onOpenTab,
    super.key,
  });

  final Progress progress;
  final ContentPack pack;
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const rules = ProgressRules();
    final now = ref.watch(clockProvider)();
    final status = rules.status(progress, now);
    final streak = rules.visibleStreak(progress, now);
    final launcher = Launcher(context, ref);
    final mistakes = ref.watch(mistakesProvider).value?.length ?? 0;
    final exams = ref.watch(examsProvider).value ?? const ExamCalendar();
    final cards = ref.watch(cardsProvider).value ?? const {};
    final focus = exams.focus(now);
    final weakest = _weakestLesson(cards, now);
    final cases = pack.cases;
    final repair = rules.repair(progress, now);
    final paused = ref.watch(pausedSessionProvider).value;
    return ListView(
      padding: Gaps.page,
      children: [
        PageTitle(
          _greeting(now),
          subtitle: _date(now),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: 'Jours de suite',
                child: Row(
                  children: [
                    Flame(
                      streak: streak,
                      lit: status == StreakStatus.safe,
                      size: 26,
                    ),
                    Text(
                      '$streak',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
              StatPill(
                emoji: '❄️',
                value: '${progress.freezes}',
                tooltip: 'Gels de série',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _HeroCard(
          status: status,
          mood: _mood(status, now),
          message: _mascotLine(status, streak, now),
          onStart: launcher.session,
        ),
        const UpdateCard(),
        if (paused != null) ...[
          const SizedBox(height: 16),
          _ResumeCard(paused, onResume: () => launcher.resume(paused)),
        ],
        if (repair != null) ...[
          const SizedBox(height: 16),
          RepairBanner(repair: repair, onStart: launcher.session),
        ],
        const SizedBox(height: 16),
        DayCard(progress),
        const SizedBox(height: 16),
        _LevelCard(progress),
        const SizedBox(height: 16),
        WeekCard(progress),
        if (focus != null)
          if (pack.subject(focus.subjectId) case final subject?) ...[
            const SizedBox(height: 16),
            _ExamBanner(
              subject: subject,
              days: focus.days,
              onExam: () => launcher.exam(subject),
              onEve: () => launcher.examEve(subject),
            ),
          ],
        Gaps.section,
        const SectionTitle('Pour toi aujourd\'hui'),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Shortcut(
                  emoji: '📒',
                  title: 'Carnet d\'erreurs',
                  detail: mistakes == 0
                      ? 'Rien à revoir 🎉'
                      : '${plural(mistakes, 'question')} à revoir',
                  color: RevizzColors.error,
                  onTap: mistakes == 0 ? null : launcher.mistakes,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Shortcut(
                  emoji: '🧮',
                  title: 'Calculs express',
                  detail: 'Valeurs nouvelles à chaque fois',
                  color: RevizzColors.night,
                  onTap: launcher.drill,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (weakest case (final lesson, final subject, final score))
          ActionCard(
            leading: SubjectBadge(subject, size: 44),
            title: 'Fiche à reprendre : ${lesson.title}',
            subtitle: '${subject.id} · ${MasteryBar.label(score)}',
            onTap: () => launcher.lesson(lesson, subject),
          ),
        if (cases.isNotEmpty)
          ActionCard(
            leading: const IconBubble(
              color: RevizzColors.fox,
              size: 44,
              child: Text('🧩', style: TextStyle(fontSize: 22)),
            ),
            title: 'Cas pratiques',
            subtitle:
                '${plural(cases.length, 'projet')} à résoudre, '
                'notés sur 20',
            onTap: () => onOpenTab(2),
          ),
      ],
    );
  }

  /// The lesson started but least known, to go back to it.
  (Lesson, Subject, double)? _weakestLesson(
    Map<String, fsrs.Card> cards,
    DateTime now,
  ) {
    final mastery = Mastery();
    (Lesson, Subject, double)? best;
    for (final lesson in pack.lessons) {
      final subject = pack.subject(lesson.subjectId);
      if (subject == null) continue;
      final score = mastery.ofNotion(lesson.notion, pack.exercises, cards, now);
      if (score == 0 || score >= 0.75) continue;
      if (best == null || score < best.$3) best = (lesson, subject, score);
    }
    return best;
  }

  static String _greeting(DateTime now) => switch (now.hour) {
    < 5 || >= 18 => 'Bonsoir 👋',
    _ => 'Bonjour 👋',
  };

  static const _days = [
    'lundi',
    'mardi',
    'mercredi',
    'jeudi',
    'vendredi',
    'samedi',
    'dimanche',
  ];
  static const _months = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];

  static String _date(DateTime d) =>
      '${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

  static FoxMood _mood(StreakStatus status, DateTime now) => switch (status) {
    StreakStatus.safe => FoxMood.happy,
    StreakStatus.lost => FoxMood.sleepy,
    StreakStatus.atRisk when now.hour >= 21 => FoxMood.sleepy,
    StreakStatus.atRisk => FoxMood.neutral,
  };

  /// Time left before midnight, the deadline of the streak.
  static String _left(DateTime now) {
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final left = midnight.difference(now);
    final h = left.inHours;
    final m = left.inMinutes % 60;
    return h > 0 ? '$h h ${m.toString().padLeft(2, '0')}' : '$m min';
  }

  static String _mascotLine(StreakStatus status, int streak, DateTime now) =>
      switch (status) {
        StreakStatus.safe => 'Flamme à l\'abri pour aujourd\'hui. Tu gères 😎',
        StreakStatus.atRisk when streak > 0 =>
          'Ta flamme de ${plural(streak, 'jour')} tient encore '
              '${_left(now)}. 3 minutes et c\'est réglé !',
        StreakStatus.atRisk => 'Première flamme à allumer. On y va ?',
        StreakStatus.lost => 'Ta flamme s\'est éteinte… on la rallume ?',
      };
}

/// The fox, its line, and the button of the day.
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.status,
    required this.mood,
    required this.message,
    required this.onStart,
  });

  final StreakStatus status;
  final FoxMood mood;
  final String message;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: const LinearGradient(
        colors: [RevizzColors.fox, RevizzColors.flame],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: [
        BoxShadow(
          color: RevizzColors.flame.withValues(alpha: 0.30),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            FoxAvatar(mood: mood, size: 72),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: RevizzColors.flame,
          ),
          onPressed: onStart,
          icon: const Icon(Icons.bolt),
          label: Text(
            status == StreakStatus.safe
                ? 'Encore une session ?'
                : 'Session du jour',
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            '${SessionPlanner.defaultSize} questions choisies selon ta mémoire',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
          ),
        ),
      ],
    ),
  );
}

/// A session left before its end: an open task stays in mind (Zeigarnik
/// effect), so the way back is one tap long.
class _ResumeCard extends StatelessWidget {
  const _ResumeCard(this.paused, {required this.onResume});

  final PausedSession paused;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final asked = paused.played.length + paused.retried.length;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onResume,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      paused.left == 0
                          ? 'Ton coffre t\'attend'
                          : 'Ta session n\'est pas finie',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Icon(Icons.play_circle_fill, color: RevizzColors.fox),
                ],
              ),
              Text(
                paused.left == 0
                    ? 'Ouvre-le pour gagner tes XP.'
                    : 'Plus que ${plural(paused.left, 'question')}'
                          '${paused.xp > 0 ? ', et ${paused.xp} XP déjà '
                                    'gagnés à garder' : ''}.',
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: asked == 0 ? 1 : 1 - paused.left / asked,
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard(this.progress);

  final Progress progress;

  @override
  Widget build(BuildContext context) {
    final left = progress.xpForLevel(progress.level + 1) - progress.xp;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Niveau ${progress.level}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                Text(
                  '⭐ ${progress.xp} XP',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress.levelProgress,
                minHeight: 10,
                color: RevizzColors.gold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Encore $left XP avant le niveau ${progress.level + 1}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// A square shortcut of the "for you" row.
class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.emoji,
    required this.title,
    required this.detail,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String detail;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBubble(
              color: color,
              size: 40,
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(detail, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );
}

/// Shown when an exam is less than a week away.
class _ExamBanner extends StatelessWidget {
  const _ExamBanner({
    required this.subject,
    required this.days,
    required this.onExam,
    required this.onEve,
  });

  final Subject subject;
  final int days;
  final VoidCallback onExam;
  final VoidCallback onEve;

  @override
  Widget build(BuildContext context) {
    final when = switch (days) {
      0 => 'aujourd\'hui',
      1 => 'demain',
      _ => 'dans $days jours',
    };
    return Card(
      margin: EdgeInsets.zero,
      color: RevizzColors.gold.withValues(alpha: 0.18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🎯 Contrôle de ${subject.name} $when',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tes sessions du jour se concentrent sur cette matière.',
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: onEve,
              icon: const Text('🌙'),
              label: const Text('Veille d\'examen · 20 min'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onExam,
              icon: const Icon(Icons.timer_outlined),
              label: const Text('Mini-contrôle chronométré'),
            ),
          ],
        ),
      ),
    );
  }
}
