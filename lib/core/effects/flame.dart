import 'package:material_ui/material_ui.dart';

import '../../features/progress/domain/engagement.dart';

/// The streak flame, whose colors grow with the streak.
class Flame extends StatelessWidget {
  const Flame({
    required this.streak,
    this.size = 28,
    this.lit = true,
    super.key,
  });

  final int streak;
  final double size;

  /// Grey when the streak is not yet kept today.
  final bool lit;

  static List<Color> colorsOf(FlameTier tier) => switch (tier) {
    FlameTier.ember => const [Color(0xFFFFC233), Color(0xFFFF7A1A)],
    FlameTier.fire => const [Color(0xFFFFD84D), Color(0xFFFF3D1F)],
    FlameTier.blaze => const [Color(0xFFFF8AE2), Color(0xFF9B5CFF)],
    FlameTier.diamond => const [Color(0xFFB6F3FF), Color(0xFF2F8CFF)],
  };

  @override
  Widget build(BuildContext context) {
    final colors = lit
        ? colorsOf(FlameTier.of(streak))
        : const [Color(0xFFD5CCC4), Color(0xFFA89E96)];
    return ShaderMask(
      shaderCallback: (rect) => LinearGradient(
        colors: colors,
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect),
      child: Icon(
        Icons.local_fire_department_rounded,
        size: size,
        color: Colors.white,
      ),
    );
  }
}
