import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../content/domain/case_study.dart';
import '../../content/domain/content_pack.dart';
import '../../insights/domain/insights.dart';
import 'launcher.dart';

/// Third tab: practical cases, free drills and mock exams.
class PracticeTab extends ConsumerWidget {
  const PracticeTab({required this.pack, super.key});

  final ContentPack pack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final launcher = Launcher(context, ref);
    final mistakes = ref.watch(mistakesProvider).value?.length ?? 0;
    final examSubjects = [
      for (final s in sortedSubjects(pack.subjects))
        if (pack.exercises.where((e) => e.subjectId == s.id).length >= 10) s,
    ];
    return ListView(
      padding: Gaps.page,
      children: [
        const PageTitle(
          'Pratique',
          subtitle: 'Mets tes connaissances en situation',
        ),
        Gaps.section,
        if (pack.cases.isNotEmpty) ...[
          const SectionTitle(
            'Cas pratiques',
            subtitle: 'Un projet fictif, étape par étape, noté sur 20',
          ),
          SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: pack.cases.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final study = pack.cases[i];
                return _CaseCard(
                  study: study,
                  subject: pack.subject(study.subjectId),
                  onTap: () => launcher.caseStudy(study),
                );
              },
            ),
          ),
          Gaps.section,
        ],
        const SectionTitle('Entraînement libre'),
        ActionCard(
          leading: const IconBubble(
            color: RevizzColors.error,
            size: 44,
            child: Text('📒', style: TextStyle(fontSize: 22)),
          ),
          title: 'Carnet d\'erreurs',
          subtitle: mistakes == 0
              ? 'Aucune erreur en attente'
              : '${plural(mistakes, 'question')} ratée${mistakes > 1 ? 's' : ''}'
                    ', jusqu\'à ce que tu les réussisses',
          onTap: mistakes == 0 ? null : launcher.mistakes,
        ),
        ActionCard(
          leading: const IconBubble(
            color: RevizzColors.night,
            size: 44,
            child: Text('🧮', style: TextStyle(fontSize: 22)),
          ),
          title: 'Calculs express',
          subtitle: 'RSA, probas, SQL, piles… avec des valeurs neuves',
          onTap: launcher.drill,
        ),
        Gaps.section,
        SectionTitle(
          'Mini-contrôles',
          subtitle:
              '${MockExam.questions} questions chronométrées, '
              'notées sur 20',
        ),
        for (final s in examSubjects)
          ActionCard(
            leading: SubjectBadge(s, size: 44),
            title: s.name,
            subtitle: s.id,
            onTap: () => launcher.exam(s),
          ),
      ],
    );
  }
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({
    required this.study,
    required this.subject,
    required this.onTap,
  });

  final CaseStudy study;
  final Subject? subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = subject;
    final color = s == null ? RevizzColors.fox : Color(s.color);
    return SizedBox(
      width: 240,
      child: Card(
        margin: EdgeInsets.zero,
        color: color.withValues(alpha: 0.12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (s != null) SubjectBadge(s, size: 40),
                    const Spacer(),
                    const Text('🧩', style: TextStyle(fontSize: 22)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  study.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
                const Spacer(),
                Text(
                  '${plural(study.steps.length, 'étape')} · ${s?.id ?? ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
