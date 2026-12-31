import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import 'diagram_kit.dart';

/// The bell curve, with the 68 % and 95 % zones.
class NormalCurve extends StatelessWidget {
  const NormalCurve({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      PaintedDiagram(
        _NormalPainter.new,
        label:
            'Loi normale : 68 % à un écart-type de la moyenne, '
            '95 % à deux écarts-types',
      ),
      DiagramCaption('Orange : 68 % · orange et bleu : 95 %'),
    ],
  );
}

class _NormalPainter extends CustomPainter {
  _NormalPainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final base = size.height - 22;
    Offset at(double t) => Offset(
      size.width * (t + 3.3) / 6.6,
      base - (base - 8) * exp(-t * t / 2),
    );
    Path under(double a, double b) {
      final path = Path()..moveTo(at(a).dx, base);
      for (var t = a; t <= b + 1e-9; t += 0.05) {
        path.lineTo(at(t).dx, at(t).dy);
      }
      return path
        ..lineTo(at(b).dx, base)
        ..close();
    }

    canvas
      ..drawPath(
        under(-2, 2),
        Paint()..color = diagramBlue.withValues(alpha: 0.35),
      )
      ..drawPath(
        under(-1, 1),
        Paint()..color = RevizzColors.fox.withValues(alpha: 0.75),
      );
    final curve = Path()..moveTo(at(-3.3).dx, at(-3.3).dy);
    for (var t = -3.3; t <= 3.3; t += 0.05) {
      curve.lineTo(at(t).dx, at(t).dy);
    }
    canvas
      ..drawPath(curve, strokeOf(ink, 3))
      ..drawLine(
        Offset(0, base),
        Offset(size.width, base),
        strokeOf(ink.withValues(alpha: 0.4), 2),
      );
    for (final (t, name) in const [
      (-2.0, 'm − 2σ'),
      (-1.0, 'm − σ'),
      (0.0, 'm'),
      (1.0, 'm + σ'),
      (2.0, 'm + 2σ'),
    ]) {
      paintText(canvas, name, Offset(at(t).dx, base + 12), ink, size: 11);
    }
  }

  @override
  bool shouldRepaint(_NormalPainter old) => old.ink != ink;
}

/// Densities of the uniform and exponential laws.
class ContinuousLaws extends StatelessWidget {
  const ContinuousLaws({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PaintedDiagram(
        (ink) => CurvesPainter(
          ink,
          xLabel: 'x →',
          curves: [
            (
              'Exponentielle E(λ)',
              RevizzColors.flame,
              (s) {
                final path = Path()..moveTo(8, 26);
                for (var i = 1; i <= 60; i++) {
                  final x = i / 60;
                  path.lineTo(
                    8 + (s.width - 8) * x,
                    s.height - 18 - (s.height - 44) * exp(-4.5 * x),
                  );
                }
                return path;
              },
            ),
            (
              'Uniforme U[a, b]',
              diagramBlue,
              (s) => Path()
                ..moveTo(s.width * .45, s.height - 18)
                ..lineTo(s.width * .45, s.height * .5)
                ..lineTo(s.width * .9, s.height * .5)
                ..lineTo(s.width * .9, s.height - 18),
            ),
          ],
        ),
        label:
            'Densité uniforme : un rectangle ; '
            'exponentielle : décroît depuis λ',
      ),
      const DiagramCaption('Probabilité = aire sous la courbe'),
    ],
  );
}
