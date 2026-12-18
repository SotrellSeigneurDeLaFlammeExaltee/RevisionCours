import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';

/// How the fox feels; it reacts to the user's day.
enum FoxMood { neutral, happy, proud, sad, sleepy }

/// The mascot, drawn like the app icon, breathing and blinking.
class FoxAvatar extends ConsumerStatefulWidget {
  const FoxAvatar({this.mood = FoxMood.neutral, this.size = 96, super.key});

  final FoxMood mood;
  final double size;

  @override
  ConsumerState<FoxAvatar> createState() => _FoxAvatarState();
}

class _FoxAvatarState extends ConsumerState<FoxAvatar>
    with SingleTickerProviderStateMixin {
  late final _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  @override
  void initState() {
    super.initState();
    if (ref.read(ambientMotionProvider)) _loop.repeat();
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: AnimatedBuilder(
      animation: _loop,
      builder: (context, _) {
        final t = _loop.value;
        // A slow breath, and a blink near the end of each loop.
        final bob = sin(t * 2 * pi) * widget.size * 0.025;
        final blink = t > 0.92 && t < 0.97;
        return Transform.translate(
          offset: Offset(0, bob),
          child: CustomPaint(painter: _FoxPainter(widget.mood, blink: blink)),
        );
      },
    ),
  );
}

class _FoxPainter extends CustomPainter {
  _FoxPainter(this.mood, {required this.blink});

  final FoxMood mood;
  final bool blink;

  static const fox = Color(0xFFFF7A1A);
  static const foxDark = Color(0xFFD6540A);
  static const cream = Color(0xFFFFF4E6);
  static const ink = Color(0xFF241832);
  static const blush = Color(0x66FF4D6D);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 1024;
    Offset p(double x, double y) => Offset(x * k, y * k);
    Path poly(List<(double, double)> pts) =>
        Path()..addPolygon([for (final (x, y) in pts) p(x, y)], true);
    List<(double, double)> mirror(List<(double, double)> pts) => [
      for (final (x, y) in pts) (1024 - x, y),
    ];
    Paint fill(Color c) => Paint()..color = c;

    const ear = [(250.0, 380.0), (300.0, 130.0), (470.0, 300.0)];
    const inner = [(290.0, 350.0), (318.0, 205.0), (420.0, 305.0)];
    // Ears droop a little when the fox is sad or sleepy.
    final droop = mood == FoxMood.sad || mood == FoxMood.sleepy;
    for (final (shape, color) in [(ear, fox), (inner, ink)]) {
      final pts = droop
          ? [for (final (x, y) in shape) (x - (380 - y) * 0.15, y + 25)]
          : shape;
      canvas.drawPath(poly(pts), fill(color));
      canvas.drawPath(poly(mirror(pts)), fill(color));
    }
    canvas.drawPath(
      poly(const [
        (240, 330),
        (512, 270),
        (784, 330),
        (860, 540),
        (512, 860),
        (164, 540),
      ]),
      fill(fox),
    );
    canvas.drawPath(
      poly(const [
        (164, 540),
        (420, 590),
        (512, 700),
        (604, 590),
        (860, 540),
        (512, 860),
      ]),
      fill(cream),
    );
    canvas.drawPath(
      poly(const [(512, 300), (560, 330), (512, 520), (464, 330)]),
      fill(foxDark),
    );
    canvas.drawPath(
      poly(const [(462, 730), (562, 730), (512, 790)]),
      fill(ink),
    );
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26 * k
      ..strokeCap = StrokeCap.round;
    for (final cx in [392.0, 632.0]) {
      final closed = blink || mood == FoxMood.sleepy;
      switch (mood) {
        case FoxMood.happy || FoxMood.proud when !blink:
          // Smiling eyes: ^ ^
          canvas.drawArc(
            Rect.fromCenter(center: p(cx, 495), width: 90 * k, height: 70 * k),
            pi,
            pi,
            false,
            stroke,
          );
        case _ when closed:
          canvas.drawLine(p(cx - 38, 485), p(cx + 38, 485), stroke);
        default:
          canvas.drawOval(
            Rect.fromCenter(center: p(cx, 480), width: 80 * k, height: 80 * k),
            fill(ink),
          );
          canvas.drawCircle(p(cx + 7, 463), 11 * k, fill(Colors.white));
      }
      if (mood == FoxMood.sad) {
        final dir = cx < 512 ? -1 : 1;
        canvas.drawLine(
          p(cx - 45 * dir, 415),
          p(cx + 40 * dir, 395),
          stroke..strokeWidth = 18 * k,
        );
        stroke.strokeWidth = 26 * k;
      }
      if (mood == FoxMood.happy || mood == FoxMood.proud) {
        canvas.drawOval(
          Rect.fromCenter(center: p(cx, 585), width: 90 * k, height: 45 * k),
          fill(blush),
        );
      }
    }
    if (mood == FoxMood.sleepy) {
      final text = TextPainter(
        text: TextSpan(
          text: 'z z',
          style: TextStyle(
            fontSize: 150 * k,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF7C6FB0),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, p(720, 120));
    }
    if (mood == FoxMood.proud) {
      final star = Paint()..color = const Color(0xFFFFC233);
      for (final (x, y, r) in [(860.0, 200.0, 50.0), (150.0, 230.0, 34.0)]) {
        canvas.drawPath(_star(p(x, y), r * k), star);
      }
    }
  }

  static Path _star(Offset c, double r) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final radius = i.isEven ? r : r * 0.4;
      final a = i * pi / 4 - pi / 2;
      final point = c + Offset(cos(a) * radius, sin(a) * radius);
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_FoxPainter old) => old.mood != mood || old.blink != blink;
}
