import 'package:material_ui/material_ui.dart';

import '../features/content/domain/content_pack.dart';

/// Shared building blocks of the screens, so they all look alike.
abstract final class Gaps {
  static const page = EdgeInsets.fromLTRB(20, 12, 20, 32);
  static const section = SizedBox(height: 28);
}

/// A page title with an optional line under it.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {this.subtitle, this.trailing, super.key});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.headlineMedium),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// The title of a group of cards.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          if (subtitle != null)
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// A subject's emoji on a tile of its color.
class SubjectBadge extends StatelessWidget {
  const SubjectBadge(this.subject, {this.size = 48, super.key});

  final Subject subject;
  final double size;

  @override
  Widget build(BuildContext context) => IconBubble(
    color: Color(subject.color),
    size: size,
    child: Text(subject.icon, style: TextStyle(fontSize: size * 0.5)),
  );
}

/// A rounded square tinted with [color], holding an icon or an emoji.
class IconBubble extends StatelessWidget {
  const IconBubble({
    required this.color,
    required this.child,
    this.size = 48,
    super.key,
  });

  final Color color;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: child,
  );
}

/// A tappable card: a bubble, a title, a line of detail.
class ActionCard extends StatelessWidget {
  const ActionCard({
    required this.leading,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.color,
    super.key,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final Color? color;

  /// Null greys the card out.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Opacity(
      opacity: onTap == null ? 0.55 : 1,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: color?.withValues(alpha: 0.10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small rounded counter, such as the streak in a header.
class StatPill extends StatelessWidget {
  const StatPill({
    required this.emoji,
    required this.value,
    this.tooltip,
    super.key,
  });

  final String emoji;
  final String value;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$emoji $value',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
      ),
    );
    return tooltip == null ? pill : Tooltip(message: tooltip, child: pill);
  }
}

/// Subjects with an R code first, in course order, then the others.
List<Subject> sortedSubjects(Iterable<Subject> subjects) =>
    [...subjects]..sort((a, b) => _rank(a).compareTo(_rank(b)));

String _rank(Subject s) => '${s.id.startsWith('R') ? 0 : 1}${s.id}';

/// "3 fiches", "1 fiche", "0 fiche".
String plural(int count, String word) => '$count $word${count > 1 ? 's' : ''}';

/// Makes the back gesture call [onLeave] instead of closing the screen:
/// a result is saved before leaving, however the user leaves.
class LeaveBySaving extends StatelessWidget {
  const LeaveBySaving({required this.onLeave, required this.child, super.key});

  final VoidCallback onLeave;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) onLeave();
    },
    child: child,
  );
}
