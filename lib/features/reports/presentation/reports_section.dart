import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/ui.dart';

/// Settings: the questions reported, to copy and send. Hidden when empty.
class ReportsSection extends ConsumerWidget {
  const ReportsSection({super.key});

  Future<void> _copy(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final pack = await ref.read(contentPackProvider.future);
    final book = await ref.read(reportsProvider.future);
    await Clipboard.setData(ClipboardData(text: book.toText(pack.version)));
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Signalements copiés, prêts à être collés.'),
        action: SnackBarAction(
          label: 'Vider la liste',
          onPressed: () => ref.read(reportsProvider.notifier).clear(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(reportsProvider).value?.length ?? 0;
    if (count == 0) return const SizedBox.shrink();
    return ListTile(
      leading: const Icon(Icons.flag_outlined),
      title: Text('${plural(count, 'question')} à vérifier'),
      subtitle: const Text(
        'Copie tes signalements pour les faire corriger dans les cours.',
      ),
      onTap: () => _copy(context, ref),
    );
  }
}
