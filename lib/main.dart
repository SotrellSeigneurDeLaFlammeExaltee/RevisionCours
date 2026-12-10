import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'features/home/presentation/home_screen.dart';

void main() => runApp(const ProviderScope(child: RevizzApp()));

class RevizzApp extends StatelessWidget {
  const RevizzApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Revizz',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    home: const HomeScreen(),
  );
}
