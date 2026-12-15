import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../insights/domain/insights.dart';
import '../../insights/presentation/report_widgets.dart';
import '../../progress/domain/progress.dart';
import '../domain/session.dart';

/// End of session: score, then a chest to open (variable reward).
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

  void _openChest() {
    HapticFeedback.mediumImpact();
    setState(() => _chestXp = const XpRules().chest(Random()));
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    await ref
        .read(sessionSaverProvider)
        .save(widget.session.firstAttempts, _baseXp + (_chestXp ?? 0));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final theme = Theme.of(context);
    return Scaffold(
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
                      child: const Center(
                        child: Text('🦊', style: TextStyle(fontSize: 96)),
                      ),
                    ),
                    Center(
                      child: Text(
                        'Session terminée !',
                        style: theme.textTheme.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _Stat('Bonnes réponses', '${s.correctCount} / ${s.total}'),
                    _Stat('Meilleur combo', '🔥 ${s.bestCombo}'),
                    _Stat('XP gagnés', '+$_baseXp'),
                    const SizedBox(height: 24),
                    _Chest(xp: _chestXp, onOpen: _openChest),
                    const SizedBox(height: 24),
                    ReportCard(SessionReport.of(s.played, s.firstAttempts)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _saving
                    ? null
                    : (_chestXp == null ? _openChest : _finish),
                child: Text(
                  _chestXp == null ? 'Ouvre ton coffre' : 'Continuer',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 17)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
      ],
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
          ? const Text(
              '🎁',
              key: ValueKey('closed'),
              style: TextStyle(fontSize: 72),
            )
          : Text(
              xp! >= 50 ? '💎 +$xp XP' : '✨ +$xp XP',
              key: const ValueKey('open'),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: RevizzColors.gold,
              ),
            ),
    ),
  );
}
