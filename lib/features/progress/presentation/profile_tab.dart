import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/effects/fox_avatar.dart';
import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../content/domain/content_pack.dart';
import '../../insights/domain/insights.dart';
import '../../insights/presentation/report_widgets.dart';
import '../../reminders/presentation/settings_screen.dart';
import '../domain/engagement.dart';
import '../domain/progress.dart';
import 'engagement_widgets.dart';

/// Fourth tab: level, records, coming exams, mastery and settings.
class ProfileTab extends ConsumerWidget {
  const ProfileTab({required this.progress, required this.pack, super.key});

  final Progress progress;
  final ContentPack pack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final cards = ref.watch(cardsProvider).value ?? const {};
    final exams = ref.watch(examsProvider).value ?? const ExamCalendar();
    final streak = const ProgressRules().visibleStreak(progress, now);
    final stats = ref.watch(badgeStatsProvider).value ?? const BadgeStats();
    final unlocked = Achievements.all.where((a) => a.unlocked(stats)).length;
    final mastery = Mastery();
    final bySubject = [
      for (final s in pack.subjects)
        (s, mastery.ofSubject(s.id, pack.exercises, cards, now)),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    final coming = [
      for (final s in pack.subjects)
        if (exams.daysUntil(s.id, now) case final days? when days >= 0)
          (s, days),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return ListView(
      padding: Gaps.page,
      children: [
        const PageTitle('Moi'),
        const SizedBox(height: 16),
        _LevelHeader(progress),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.1,
          children: [
            _Stat('🔥', '$streak', 'jours de suite'),
            _Stat('🏆', '${progress.bestStreak}', 'meilleure série'),
            _Stat('📚', '${cards.length}', 'questions vues'),
            _Stat('❄️', '${progress.freezes}', 'gels de série'),
          ],
        ),
        Gaps.section,
        const SectionTitle(
          'Objectif du jour',
          subtitle: 'Les XP à gagner chaque jour pour remplir ton anneau',
        ),
        const GoalPicker(),
        Gaps.section,
        SectionTitle(
          'Badges',
          subtitle: '$unlocked sur ${Achievements.all.length} débloqués',
        ),
        BadgesGrid(stats),
        Gaps.section,
        const SectionTitle(
          'Contrôles à venir',
          subtitle: 'À 7 jours, les sessions se concentrent sur la matière',
        ),
        if (coming.isEmpty)
          const Text(
            'Aucune date pour l\'instant : ajoute-la depuis l\'onglet '
            '« S\'entraîner » d\'une matière.',
          )
        else
          for (final (s, days) in coming)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: SubjectBadge(s, size: 40),
                title: Text(
                  s.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                trailing: Text(
                  switch (days) {
                    0 => 'Aujourd\'hui',
                    1 => 'Demain',
                    _ => 'J-$days',
                  },
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: days <= ExamCalendar.focusDays
                        ? RevizzColors.flame
                        : null,
                  ),
                ),
              ),
            ),
        Gaps.section,
        const SectionTitle('Maîtrise par matière'),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final (s, score) in bySubject)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SubjectBadge(s, size: 32),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              MasteryBar(score),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        Gaps.section,
        ActionCard(
          leading: const IconBubble(
            color: RevizzColors.night,
            size: 44,
            child: Icon(Icons.settings_outlined),
          ),
          title: 'Réglages',
          subtitle: 'Rappels, sons, sauvegarde et mise à jour des cours',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          ),
        ),
      ],
    );
  }
}

class _LevelHeader extends StatelessWidget {
  const _LevelHeader(this.progress);

  final Progress progress;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: RevizzColors.night,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Row(
      children: [
        const FoxAvatar(mood: FoxMood.happy, size: 80),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Niveau ${progress.level}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                '${progress.xp} XP gagnés',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress.levelProgress,
                  minHeight: 8,
                  color: RevizzColors.gold,
                  backgroundColor: Colors.white24,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat(this.emoji, this.value, this.label);

  final String emoji;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
