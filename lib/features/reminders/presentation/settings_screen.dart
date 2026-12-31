import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../backup/presentation/backup_section.dart';
import '../../reports/presentation/reports_section.dart';
import '../domain/reminders.dart';

/// Reminders, sounds, course content and backup.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _checking = false;

  Future<void> _save(ReminderSettings s) =>
      ref.read(reminderSettingsProvider.notifier).save(s);

  Future<void> _pickTime(ReminderSettings s) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.hour, minute: s.minute),
      helpText: 'Heure du rappel',
    );
    if (time != null) {
      await _save(s.copyWith(hour: time.hour, minute: time.minute));
    }
  }

  Future<void> _checkContent() async {
    setState(() => _checking = true);
    final version = await ref.read(contentUpdateProvider).check();
    if (!mounted) return;
    setState(() => _checking = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          version == null
              ? 'Tes cours sont déjà à jour.'
              : 'Nouveaux cours installés (version $version).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(reminderSettingsProvider).value;
    final pack = ref.watch(contentPackProvider).value;
    final prefs = ref.watch(prefsProvider).value;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text('Rappels', style: theme.textTheme.titleLarge),
          if (settings != null) ...[
            SwitchListTile(
              title: const Text('Me rappeler de réviser'),
              subtitle: const Text(
                'Un rappel par jour, et un autre à 20 h 30 si ta flamme '
                'est en danger.',
              ),
              value: settings.enabled,
              onChanged: (on) => _save(settings.copyWith(enabled: on)),
            ),
            ListTile(
              enabled: settings.enabled,
              leading: const Icon(Icons.alarm),
              title: const Text('Heure du rappel'),
              trailing: Text(
                '${settings.hour.toString().padLeft(2, '0')} h '
                '${settings.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              onTap: () => _pickTime(settings),
            ),
          ],
          if (prefs != null) ...[
            const SizedBox(height: 20),
            Text('Ambiance', style: theme.textTheme.titleLarge),
            SwitchListTile(
              title: const Text('Sons'),
              subtitle: const Text(
                'Bonne réponse, combo, coffre et célébrations.',
              ),
              value: prefs.sound,
              onChanged: (on) => ref
                  .read(prefsProvider.notifier)
                  .save(prefs.copyWith(sound: on)),
            ),
          ],
          const SizedBox(height: 20),
          Text('Cours', style: theme.textTheme.titleLarge),
          ListTile(
            leading: const Icon(Icons.library_books_outlined),
            title: Text('Version des cours : ${pack?.version ?? '…'}'),
            subtitle: const Text(
              'Les nouveaux cours arrivent sans réinstaller l\'appli. '
              'Ils sont signés : un contenu modifié est refusé.',
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: _checking ? null : _checkContent,
              icon: const Icon(Icons.sync),
              label: Text(
                _checking ? 'Recherche…' : 'Chercher de nouveaux cours',
              ),
            ),
          ),
          const ReportsSection(),
          const SizedBox(height: 20),
          const BackupSection(),
          if (ref.watch(appVersionProvider) case final version?)
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text('Revizz $version'),
              subtitle: const Text(
                'Une nouvelle version s\'annonce sur l\'accueil.',
              ),
            ),
        ],
      ),
    );
  }
}
