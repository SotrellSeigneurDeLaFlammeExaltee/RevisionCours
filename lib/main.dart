import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/providers.dart';
import 'core/theme.dart';
import 'features/home/presentation/home_screen.dart';

void main() => runApp(const ProviderScope(child: RevizzApp()));

class RevizzApp extends ConsumerStatefulWidget {
  const RevizzApp({super.key});

  @override
  ConsumerState<RevizzApp> createState() => _RevizzAppState();
}

class _RevizzAppState extends ConsumerState<RevizzApp> {
  @override
  void initState() {
    super.initState();
    // Reschedules reminders and refreshes the widget at each launch.
    Future.microtask(() => ref.read(engagementSyncProvider).sync());
    // Fetches new signed course content in the background.
    Future.microtask(() => ref.read(contentUpdateProvider).check());
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Revizz',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    home: const HomeScreen(),
  );
}
