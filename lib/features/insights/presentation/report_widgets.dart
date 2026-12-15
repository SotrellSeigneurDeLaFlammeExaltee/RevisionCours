import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../domain/insights.dart';

/// A notion without its subject prefix: "R3.07 · Triggers" → "Triggers".
String shortNotion(String notion) {
  final i = notion.indexOf('· ');
  return i < 0 ? notion : notion.substring(i + 2);
}

/// End-of-quiz summary: notions to review, then notions mastered.
class ReportCard extends StatelessWidget {
  const ReportCard(this.report, {super.key});

  final SessionReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bilan', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        if (report.toReview.isEmpty)
          const Text('Tout est juste du premier coup. Rien à revoir !')
        else ...[
          const Text('À revoir (lis la fiche, puis entraîne-toi dessus) :'),
          for (final n in report.toReview)
            _Line(n, color: RevizzColors.error, icon: Icons.replay),
        ],
        if (report.mastered.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('Maîtrisé aujourd\'hui :'),
          for (final n in report.mastered)
            _Line(n, color: RevizzColors.success, icon: Icons.check_circle),
        ],
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.result, {required this.color, required this.icon});

  final NotionResult result;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(shortNotion(result.notion))),
        Text(
          '${result.right}/${result.total}',
          style: TextStyle(fontWeight: FontWeight.w800, color: color),
        ),
      ],
    ),
  );
}

/// A bar showing how well a sheet is known.
class MasteryBar extends StatelessWidget {
  const MasteryBar(this.score, {super.key});

  final double score;

  static String label(double score) => switch (Mastery.level(score)) {
    MasteryLevel.none => 'Pas commencé',
    MasteryLevel.started => 'Débuté',
    MasteryLevel.ongoing => 'En cours',
    MasteryLevel.solid => 'Maîtrisé',
  };

  @override
  Widget build(BuildContext context) {
    final color = switch (Mastery.level(score)) {
      MasteryLevel.solid => RevizzColors.success,
      MasteryLevel.ongoing => RevizzColors.gold,
      _ => RevizzColors.fox,
    };
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: score,
              minHeight: 8,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${label(score)} · ${(score * 100).round()} %',
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
