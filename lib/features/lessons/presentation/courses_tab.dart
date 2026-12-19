import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/ui.dart';
import '../../content/domain/content_pack.dart';
import '../../content/domain/lesson.dart';
import '../../home/presentation/launcher.dart';
import '../../insights/domain/insights.dart';
import 'subject_screen.dart';

/// Second tab: every subject as a card, and a search over the sheets.
class CoursesTab extends ConsumerStatefulWidget {
  const CoursesTab({required this.pack, super.key});

  final ContentPack pack;

  @override
  ConsumerState<CoursesTab> createState() => _CoursesTabState();
}

class _CoursesTabState extends ConsumerState<CoursesTab> {
  String _query = '';

  static String _fold(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[àâä]'), 'a')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll(RegExp('[ôö]'), 'o')
      .replaceAll(RegExp('[ùûü]'), 'u')
      .replaceAll('ç', 'c');

  List<Lesson> _matches() {
    final q = _fold(_query.trim());
    return [
      for (final l in widget.pack.lessons)
        if (_fold(l.title).contains(q) ||
            l.sections.any((s) => _fold(s.heading).contains(q)))
          l,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pack = widget.pack;
    final launcher = Launcher(context, ref);
    final now = ref.watch(clockProvider)();
    final cards = ref.watch(cardsProvider).value ?? const {};
    final mastery = Mastery();
    final searching = _query.trim().length >= 2;
    final subjects = sortedSubjects(pack.subjects);
    return ListView(
      padding: Gaps.page,
      children: [
        PageTitle(
          'Cours',
          subtitle:
              '${plural(pack.subjects.length, 'matière')} · '
              '${plural(pack.lessons.length, 'fiche')}',
        ),
        const SizedBox(height: 16),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'Chercher une fiche (jointure, RSA, session…)',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (searching)
          ..._results(context, launcher)
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 172,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: subjects.length,
            itemBuilder: (context, i) {
              final s = subjects[i];
              return _SubjectCard(
                subject: s,
                lessons: pack.lessonsOf(s.id).length,
                mastery: mastery.ofSubject(s.id, pack.exercises, cards, now),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SubjectScreen(
                      subject: s,
                      pack: pack,
                      onStart: launcher.session,
                      onExam: () => launcher.exam(s),
                      onEve: () => launcher.examEve(s),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  List<Widget> _results(BuildContext context, Launcher launcher) {
    final found = _matches();
    if (found.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('Aucune fiche ne correspond.')),
        ),
      ];
    }
    return [
      for (final lesson in found)
        if (widget.pack.subject(lesson.subjectId) case final subject?)
          ActionCard(
            leading: SubjectBadge(subject, size: 40),
            title: lesson.title,
            subtitle: subject.name,
            onTap: () => launcher.lesson(lesson, subject),
          ),
    ];
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.subject,
    required this.lessons,
    required this.mastery,
    required this.onTap,
  });

  final Subject subject;
  final int lessons;
  final double mastery;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(subject.color);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SubjectBadge(subject, size: 44),
                  const Spacer(),
                  Text(
                    subject.id,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                subject.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: mastery,
                  minHeight: 6,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${lessons == 0 ? 'Quiz seul' : plural(lessons, 'fiche')}'
                ' · ${(mastery * 100).round()} %',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
