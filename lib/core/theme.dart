import 'package:material_ui/material_ui.dart';

/// Revizz palette: a fox orange, vivid feedback colors.
abstract final class RevizzColors {
  static const fox = Color(0xFFFF7A1A);
  static const night = Color(0xFF2B1D52);
  static const success = Color(0xFF22C55E);
  static const error = Color(0xFFFF4D6D);
  static const gold = Color(0xFFFFC233);
  static const flame = Color(0xFFFF5A1F);
}

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: RevizzColors.fox,
    primary: RevizzColors.fox,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontWeight: FontWeight.w900),
      titleLarge: TextStyle(fontWeight: FontWeight.w800),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}
