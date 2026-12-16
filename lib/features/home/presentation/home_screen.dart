import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../content/domain/content_pack.dart';
import '../../lessons/presentation/courses_tab.dart';
import '../../progress/domain/progress.dart';
import '../../progress/presentation/profile_tab.dart';
import 'practice_tab.dart';
import 'today_tab.dart';

/// The app's frame: four tabs and a navigation bar.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;

  void _open(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final pack = ref.watch(contentPackProvider);
    return PopScope(
      // Back goes to the first tab before leaving the app.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: switch ((progress, pack)) {
            (AsyncData(value: final p), AsyncData(value: final c)) => _tabs(
              p,
              c,
            ),
            (AsyncError(:final error), _) || (_, AsyncError(:final error)) =>
              Center(child: Text('Oups : $error')),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _open,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.local_fire_department_outlined),
              selectedIcon: Icon(Icons.local_fire_department),
              label: 'Aujourd\'hui',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Cours',
            ),
            NavigationDestination(
              icon: Icon(Icons.extension_outlined),
              selectedIcon: Icon(Icons.extension),
              label: 'Pratique',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Moi',
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabs(Progress progress, ContentPack pack) => IndexedStack(
    index: _tab,
    children: [
      TodayTab(progress: progress, pack: pack, onOpenTab: _open),
      CoursesTab(pack: pack),
      PracticeTab(pack: pack),
      ProfileTab(progress: progress, pack: pack),
    ],
  );
}
