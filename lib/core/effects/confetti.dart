import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A one-shot burst of confetti over its child.
class Confetti extends StatefulWidget {
  const Confetti({required this.child, this.pieces = 90, super.key});

  final Widget child;
  final int pieces;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();
  late final _pieces = _Piece.burst(Random(), widget.pieces);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _ConfettiPainter(_pieces, _controller.value),
            ),
          ),
        ),
      ),
    ],
  );
}

class _Piece {
  _Piece(this.angle, this.speed, this.spin, this.color, this.size, this.x);

  static const colors = [
    Color(0xFFFF7A1A),
    Color(0xFFFFC233),
    Color(0xFF2EC27E),
    Color(0xFF4C7DFF),
    Color(0xFFFF4D6D),
    Color(0xFF9B5CFF),
  ];

  static List<_Piece> burst(Random r, int n) => [
    for (var i = 0; i < n; i++)
      _Piece(
        -pi / 2 + (r.nextDouble() - 0.5) * 1.6,
        0.9 + r.nextDouble() * 0.9,
        (r.nextDouble() - 0.5) * 18,
        colors[r.nextInt(colors.length)],
        6 + r.nextDouble() * 7,
        0.2 + r.nextDouble() * 0.6,
      ),
  ];

  final double angle;
  final double speed;
  final double spin;
  final Color color;
  final double size;

  /// Launch point, as a fraction of the width.
  final double x;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);

  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0 || t == 1) return;
    final fade = t < 0.75 ? 1.0 : (1 - t) / 0.25;
    final h = size.height;
    for (final p in pieces) {
      // Thrown upwards from the bottom third, then gravity.
      final dx = cos(p.angle) * p.speed * h * 0.5 * t;
      final dy = sin(p.angle) * p.speed * h * 1.1 * t + 1.3 * h * t * t;
      final pos = Offset(p.x * size.width + dx, h * 0.75 + dy);
      canvas
        ..save()
        ..translate(pos.dx, pos.dy)
        ..rotate(p.spin * t)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.55,
          ),
          Paint()..color = p.color.withValues(alpha: fade),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
