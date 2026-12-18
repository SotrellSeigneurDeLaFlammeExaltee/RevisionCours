import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A ring that fills towards a goal, with whatever sits in its middle.
class GoalRing extends StatelessWidget {
  const GoalRing({
    required this.value,
    required this.color,
    required this.child,
    this.size = 72,
    this.stroke = 9,
    this.track,
    super.key,
  });

  /// 0..1; above 1 the ring is simply full.
  final double value;
  final Color color;
  final Color? track;
  final double size;
  final double stroke;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0, 1).toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => CustomPaint(
        painter: _RingPainter(
          v,
          color,
          track ?? color.withValues(alpha: 0.18),
          stroke,
        ),
        child: Center(child: child),
      ),
      child: child,
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.track, this.stroke);

  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * pi, false, paint..color = track);
    if (value > 0) {
      canvas.drawArc(
        rect,
        -pi / 2,
        2 * pi * value,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color;
}
