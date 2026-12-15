import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../content/domain/content_pack.dart';
import '../../progress/domain/progress.dart';
import '../../lessons/presentation/subject_screen.dart';
import '../../review/domain/memory.dart';
import '../../session/presentation/session_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _start(
    BuildContext context,
    WidgetRef ref, {
    String? subjectId,
    String? notion,
  }) async {
    final pack = await ref.read(contentPackProvider.future);
    final cards = await ref.read(localStoreProvider).loadAll();
    final generators = ref.read(generatorsProvider);
    final random = Random();
    final planned = SessionPlanner().plan(
      pool: pack.exercises,
      cards: cards,
      now: ref.read(clockProvider)(),
      subjectId: subjectId,
      notion: notion,
    );
    // Generated exercises get new values every time they are played.
    final exercises = [for (final e in planned) generators.refresh(e, random)];
    if (exercises.isEmpty || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionScreen(exercises: exercises),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final pack = ref.watch(contentPackProvider);
    return Scaffold(
      body: SafeArea(
        child: switch ((progress, pack)) {
          (AsyncData(value: final p), AsyncData(value: final c)) => _Home(
            progress: p,
            pack: c,
            now: ref.watch(clockProvider)(),
            onStart: ({subjectId, notion}) =>
                _start(context, ref, subjectId: subjectId, notion: notion),
          ),
          (AsyncError(:final error), _) ||
          (_, AsyncError(:final error)) => Center(child: Text('Oups : $error')),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({
    required this.progress,
    required this.pack,
    required this.now,
    required this.onStart,
  });

  final Progress progress;
  final ContentPack pack;
  final DateTime now;
  final StartSession onStart;

  @override
  Widget build(BuildContext context) {
    const rules = ProgressRules();
    final status = rules.status(progress, now);
    final streak = rules.visibleStreak(progress, now);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _TopBar(progress: progress, streak: streak, status: status),
        const SizedBox(height: 24),
        _Mascot(message: _mascotLine(status, streak)),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onStart,
          icon: const Icon(Icons.bolt),
          label: Text(
            status == StreakStatus.safe
                ? 'Encore une session ?'
                : 'Session du jour',
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Matières et fiches',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        for (final s in pack.subjects)
          _SubjectTile(
            subject: s,
            lessons: pack.lessonsOf(s.id).length,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    SubjectScreen(subject: s, pack: pack, onStart: onStart),
              ),
            ),
          ),
      ],
    );
  }

  static String _mascotLine(
    StreakStatus status,
    int streak,
  ) => switch (status) {
    StreakStatus.safe => 'Flamme à l\'abri pour aujourd\'hui. Tu gères 😎',
    StreakStatus.atRisk when streak > 0 =>
      'Ta flamme de $streak jour${streak > 1 ? 's' : ''} s\'éteint ce soir. '
          '3 minutes et c\'est réglé !',
    StreakStatus.atRisk => 'Première flamme à allumer. On y va ?',
    StreakStatus.lost => 'Ta flamme s\'est éteinte… on la rallume ?',
  };
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.progress,
    required this.streak,
    required this.status,
  });

  final Progress progress;
  final int streak;
  final StreakStatus status;

  @override
  Widget build(BuildContext context) {
    final lit = status == StreakStatus.safe;
    return Row(
      children: [
        Text(
          '🔥 $streak',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: lit ? RevizzColors.flame : Colors.grey,
          ),
        ),
        const SizedBox(width: 16),
        Text(
          '❄️ ${progress.freezes}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Niveau ${progress.level} · ${progress.xp} XP',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress.levelProgress,
                  minHeight: 10,
                  color: RevizzColors.gold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Mascot extends StatelessWidget {
  const _Mascot({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Text('🦊', style: TextStyle(fontSize: 64)),
      const SizedBox(width: 12),
      Expanded(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(message, style: const TextStyle(fontSize: 16)),
          ),
        ),
      ),
    ],
  );
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({
    required this.subject,
    required this.lessons,
    required this.onTap,
  });

  final Subject subject;
  final int lessons;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(subject.color);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: color.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color, width: 2),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color,
          child: const Icon(Icons.school, color: Colors.white),
        ),
        title: Text(
          subject.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          lessons == 0
              ? subject.id
              : '${subject.id} · $lessons fiche${lessons > 1 ? 's' : ''}',
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
