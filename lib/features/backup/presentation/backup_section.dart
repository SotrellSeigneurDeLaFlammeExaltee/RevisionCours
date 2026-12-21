import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../domain/backup.dart';

/// Settings: copy the whole progress as text, or put a copy back.
class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  Future<void> _copy(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = await ref.read(backupServiceProvider).export();
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Sauvegarde copiée. Colle-la dans une note ou un mail à toi-même.',
        ),
      ),
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final backup = await showDialog<Backup>(
      context: context,
      builder: (_) => const _RestoreDialog(),
    );
    if (backup == null) return;
    String message;
    try {
      await ref.read(backupServiceProvider).restore(backup);
      message = 'Progression restaurée. Content de te revoir !';
    } on BackupException catch (e) {
      message = e.message;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Sauvegarde', style: Theme.of(context).textTheme.titleLarge),
      ListTile(
        leading: const Icon(Icons.copy_all_outlined),
        title: const Text('Copier ma progression'),
        subtitle: const Text(
          'Tout reste sur ton téléphone : fais une copie avant d\'en changer '
          'ou de désinstaller l\'appli.',
        ),
        onTap: () => _copy(context, ref),
      ),
      ListTile(
        leading: const Icon(Icons.settings_backup_restore),
        title: const Text('Restaurer une sauvegarde'),
        subtitle: const Text('Remplace la progression actuelle.'),
        onTap: () => _restore(context, ref),
      ),
    ],
  );
}

/// Pastes a backup, checks it and asks for confirmation.
class _RestoreDialog extends ConsumerStatefulWidget {
  const _RestoreDialog();

  @override
  ConsumerState<_RestoreDialog> createState() => _RestoreDialogState();
}

class _RestoreDialogState extends ConsumerState<_RestoreDialog> {
  final _input = TextEditingController();
  Backup? _backup;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _check(String text) {
    Backup? backup;
    String? error;
    if (text.trim().isNotEmpty) {
      try {
        backup = ref.read(backupCodecProvider).decode(text);
      } on BackupException catch (e) {
        error = e.message;
      }
    }
    setState(() {
      _backup = backup;
      _error = error;
    });
  }

  Future<void> _paste() async {
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    _input.text = clip?.text ?? '';
    _check(_input.text);
  }

  static String _day(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final backup = _backup;
    return AlertDialog(
      title: const Text('Restaurer une sauvegarde'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _input,
              onChanged: _check,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Colle ta sauvegarde ici',
                errorText: _error,
                errorMaxLines: 3,
                border: const OutlineInputBorder(),
              ),
            ),
            TextButton.icon(
              onPressed: _paste,
              icon: const Icon(Icons.content_paste),
              label: const Text('Coller'),
            ),
            if (backup != null)
              Text(
                'Sauvegarde du ${_day(backup.madeAt)}. Elle remplacera ta '
                'progression actuelle.',
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: backup == null
              ? null
              : () => Navigator.of(context).pop(backup),
          child: const Text('Restaurer'),
        ),
      ],
    );
  }
}
