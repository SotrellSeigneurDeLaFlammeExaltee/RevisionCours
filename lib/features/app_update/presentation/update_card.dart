import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';

/// Offers the new version of the app; draws nothing when there is none.
class UpdateCard extends ConsumerWidget {
  const UpdateCard({super.key});

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final version = ref.read(appUpdateProvider).value;
    if (version == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final link = ref.read(appReleaseSourceProvider).downloadOf(version);
    if (await ref.read(linkOpenerProvider).open(link)) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Impossible d\'ouvrir le navigateur.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appUpdateProvider).value;
    if (version == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const IconBubble(
            color: RevizzColors.success,
            size: 44,
            child: Icon(Icons.download_rounded, color: RevizzColors.success),
          ),
          title: Text(
            'Revizz $version est disponible',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          subtitle: const Text(
            'Télécharge puis ouvre le fichier : ta progression est gardée.',
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _download(context, ref),
        ),
      ),
    );
  }
}
