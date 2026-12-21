import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/effects/count_up.dart';
import '../../../core/effects/fox_avatar.dart';
import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../feedback/domain/sound.dart';
import '../../insights/domain/insights.dart';
import '../../insights/presentation/report_widgets.dart';
import '../../progress/domain/progress.dart';
import '../../progress/presentation/celebration_screen.dart';
import '../domain/session.dart';

/// End of session: stars, score, then a chest to open (variable reward).
class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen(this.session, {super.key});

  final Session session;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  int? _chestXp;
  bool _saving = false;

  int get _baseXp => widget.session.xp + XpRules.sessionBonus;

  @override
  void initState() {
    super.initState();
    ref.read(soundProvider).play(Sfx.complete);
  }

  void _openChest() {
    HapticFeedback.mediumImpact();
    ref.read(soundProvider).play(Sfx.chest);
    setState(() => _chestXp = const XpRules().chest(Random()));
  }

  void _next() {
    if (!_saving) _chestXp == null ? _openChest() : _finish();
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    final outcome = await ref
        .read(sessionSaverProvider)
        .save(widget.session.firstAttempts, _baseXp + (_chestXp ?? 0));
    await ref.read(pausedSessionProvider.notifier).clear();
    if (mounted) celebrateOrClose(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final theme = Theme.of(context);
    final stars = Stars.of(s.correctCount, s.total);
    return LeaveBySaving(
      onLeave: _next,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.elasticOut,
                        builder: (context, v, child) =>
                            Transform.scale(scale: v, child: child),
                        child: Center(
                          child: FoxAvatar(
                            mood: stars >= 2 ? FoxMood.proud : FoxMood.happy,
                            size: 120,
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          'Session terminée !',
                          style: theme.textTheme.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Stars(stars),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _Tile(
                            color: RevizzColors.success,
                            label: 'Justes',
                            child: Text(
                              '${s.correctCount}/${s.total}',
                              style: _Tile.value,
                            ),
                          ),
                          const SizedBox(width: 10),
                          _Tile(
                            color: RevizzColors.flame,
                            label: 'Meilleur combo',
                            child: Text('x${s.bestCombo}', style: _Tile.value),
                          ),
                          const SizedBox(width: 10),
                          _Tile(
                            color: RevizzColors.gold,
                            label: 'XP',
                            child: CountUp(
                              _baseXp,
                              prefix: '+',
                              style: _Tile.value,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _Chest(xp: _chestXp, onOpen: _openChest),
                      const SizedBox(height: 24),
                      ReportCard(SessionReport.of(s.played, s.firstAttempts)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _saving ? null : _next,
                  child: Text(
                    _chestXp == null ? 'Ouvre ton coffre' : 'Continuer',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One to three stars, popping in one after the other.
class Stars extends StatelessWidget {
  const Stars(this.count, {super.key});

  final int count;

  /// 1 star for finishing, 2 from 80 % right, 3 without a mistake.
  static int of(int right, int total) {
    if (total == 0 || right == total) return 3;
    return right / total >= 0.8 ? 2 : 1;
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < 3; i++)
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 500 + 250 * i),
          curve: Interval(0.4 * i / 2 + 0.2, 1, curve: Curves.elasticOut),
          builder: (context, v, child) =>
              Transform.scale(scale: v, child: child),
          child: Padding(
            padding: EdgeInsets.only(bottom: i == 1 ? 14 : 0),
            child: Icon(
              Icons.star_rounded,
              size: i == 1 ? 64 : 52,
              color: i < count
                  ? RevizzColors.gold
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
    ],
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.color, required this.label, required this.child});

  static const value = TextStyle(fontSize: 22, fontWeight: FontWeight.w900);

  final Color color;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 2),
        color: color.withValues(alpha: 0.10),
      ),
      child: Column(
        children: [
          child,
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    ),
  );
}

class _Chest extends StatelessWidget {
  const _Chest({required this.xp, required this.onOpen});

  final int? xp;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: xp == null ? onOpen : null,
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
      child: xp == null
          ? const Column(
              key: ValueKey('closed'),
              children: [
                Text('🎁', style: TextStyle(fontSize: 72)),
                Text('Un bonus t\'attend : de 5 à 100 XP'),
              ],
            )
          : Center(
              key: const ValueKey('open'),
              child: CountUp(
                xp!,
                prefix: xp! >= 50 ? '💎 +' : '✨ +',
                suffix: ' XP',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: RevizzColors.gold,
                ),
              ),
            ),
    ),
  );
}
