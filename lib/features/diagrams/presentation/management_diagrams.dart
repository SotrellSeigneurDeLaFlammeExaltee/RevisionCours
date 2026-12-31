import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import 'diagram_kit.dart';

class ScrumCycle extends StatelessWidget {
  const ScrumCycle({super.key});

  @override
  Widget build(BuildContext context) => const DiagramFlow([
    ('Backlog produit', 'géré par le PO', diagramBlue),
    ('Sprint planning', 'quoi puis comment', diagramViolet),
    ('Sprint', '≤ 1 mois · mêlée 15 min / jour', RevizzColors.success),
    ('Revue', 'améliore le produit', RevizzColors.fox),
    ('Rétro', 'améliore le processus', RevizzColors.night),
  ]);
}

class PlanningChain extends StatelessWidget {
  const PlanningChain({super.key});

  @override
  Widget build(BuildContext context) => const DiagramFlow([
    ('1. PBS', 'livrables', RevizzColors.fox),
    ('2. WBS', 'tâches', diagramViolet),
    ('3. Durées', 'j·h', diagramBlue),
    ('4. RBS · CBS', 'ressources, coûts', RevizzColors.success),
    ('5. PERT · MPM', 'ordonnancement', RevizzColors.flame),
    ('6. GANTT', 'échéancier', RevizzColors.night),
  ]);
}

class FiveProcesses extends StatelessWidget {
  const FiveProcesses({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: diagramViolet, width: 2),
          ),
          child: const Column(
            children: [
              Text(
                'Surveillance et maîtrise (tout le long)',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8),
              DiagramFlow([
                ('Démarrage', 'QUOI ?', RevizzColors.fox),
                ('Planification', 'QUAND ? QUI ? COMMENT ?', diagramBlue),
                ('Exécution', '⇄ avec la planification', RevizzColors.success),
                ('Clôture', 'bilan', RevizzColors.night),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

class QcdTriangle extends StatelessWidget {
  const QcdTriangle({super.key});

  @override
  Widget build(BuildContext context) => PaintedDiagram(
    _TrianglePainter.new,
    label: 'Triangle qualité, coûts, délais',
  );
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final top = Offset(size.width / 2, 24);
    final left = Offset(size.width * 0.18, size.height - 24);
    final right = Offset(size.width * 0.82, size.height - 24);
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(left.dx, left.dy)
        ..lineTo(right.dx, right.dy)
        ..close(),
      strokeOf(RevizzColors.fox),
    );
    paintText(
      canvas,
      'Qualité / périmètre',
      top - const Offset(0, 14),
      diagramViolet,
    );
    paintText(canvas, 'Coûts', left + const Offset(0, 14), diagramBlue);
    paintText(
      canvas,
      'Délais',
      right + const Offset(0, 14),
      RevizzColors.success,
    );
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.ink != ink;
}

class ProjectParadox extends StatelessWidget {
  const ProjectParadox({super.key});

  @override
  Widget build(BuildContext context) => PaintedDiagram(
    (ink) => CurvesPainter(
      ink,
      xLabel: 'temps →',
      curves: [
        (
          'Capacité d\'action',
          RevizzColors.fox,
          (s) => Path()
            ..moveTo(12, 30)
            ..cubicTo(
              s.width * .4,
              34,
              s.width * .6,
              s.height - 30,
              s.width,
              s.height - 26,
            ),
        ),
        (
          'Connaissance',
          diagramBlue,
          (s) => Path()
            ..moveTo(12, s.height - 26)
            ..cubicTo(
              s.width * .4,
              s.height - 30,
              s.width * .6,
              34,
              s.width,
              30,
            ),
        ),
      ],
    ),
    label: 'Paradoxe : la capacité d\'action baisse, la connaissance monte',
  );
}

class SCurve extends StatelessWidget {
  const SCurve({super.key});

  @override
  Widget build(BuildContext context) => PaintedDiagram(
    (ink) => CurvesPainter(
      ink,
      xLabel: 'temps →',
      curves: [
        (
          'Valeur planifiée (VP)',
          diagramBlue,
          (s) => Path()
            ..moveTo(12, s.height - 20)
            ..cubicTo(
              s.width * .55,
              s.height - 20,
              s.width * .45,
              34,
              s.width,
              34,
            ),
        ),
        (
          'Coût réel (CR)',
          RevizzColors.error,
          (s) => Path()
            ..moveTo(12, s.height - 20)
            ..cubicTo(
              s.width * .4,
              s.height - 20,
              s.width * .35,
              50,
              s.width * .7,
              40,
            ),
        ),
      ],
    ),
    label: 'Courbe en S : valeur planifiée et coût réel',
  );
}
