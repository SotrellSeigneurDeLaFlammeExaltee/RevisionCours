import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';

/// Maps a diagram id from the content pack to the widget that draws it.
///
/// A new diagram is one new entry: nothing else changes. An id the app
/// does not know (pack newer than the app) draws nothing.
class DiagramRegistry {
  const DiagramRegistry(this._builders);

  static final defaults = DiagramRegistry({
    'scrum_cycle': (_) => const _ScrumCycle(),
    'five_processes': (_) => const _FiveProcesses(),
    'planning_chain': (_) => const _PlanningChain(),
    'qcd_triangle': (_) => const _QcdTriangle(),
    'project_paradox': (_) => const _ProjectParadox(),
    's_curve': (_) => const _SCurve(),
    'http_request': (_) => const _Flow([
      ('Navigateur', 'requête GET / POST', _blue),
      ('Serveur PHP', 'exécute le script', _violet),
      ('Base MySQL', 'via PDO', RevizzColors.success),
      ('Navigateur', 'reçoit du HTML', _blue),
    ]),
    'php_session': (_) => const _Flow([
      ('session_start()', 'crée ou reprend', RevizzColors.fox),
      ('Cookie PHPSESSID', 'seul l\'id voyage', _blue),
      (r'$_SESSION', 'données sur le serveur', _violet),
      ('session_destroy()', 'à la déconnexion', RevizzColors.night),
    ]),
    'prg': (_) => const _Flow([
      ('POST', 'formulaire envoyé', RevizzColors.fox),
      ('Traitement', 'valider, enregistrer', _violet),
      ('302 Location', 'redirection', RevizzColors.flame),
      ('GET', 'page de résultat', RevizzColors.success),
    ]),
    'mvc': (_) => const _Flow([
      ('Requête', 'index.php?action=…', _blue),
      ('Contrôleur', 'chef d\'orchestre', RevizzColors.fox),
      ('Modèle', 'données, PDO', RevizzColors.success),
      ('Vue', 'HTML seulement', _violet),
    ]),
  });

  final Map<String, WidgetBuilder> _builders;

  bool knows(String? id) => _builders.containsKey(id);

  Widget build(BuildContext context, String? id) {
    final builder = _builders[id];
    if (builder == null) return const SizedBox.shrink();
    return DiagramCard(child: builder(context));
  }
}

/// Frame shared by every diagram.
class DiagramCard extends StatelessWidget {
  const DiagramCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant, width: 2),
      ),
      child: child,
    );
  }
}

const _blue = Color(0xFF3B82F6);
const _violet = Color(0xFFA855F7);

typedef _Step = (String label, String detail, Color color);

/// Steps joined by arrows, wrapping on narrow screens.
class _Flow extends StatelessWidget {
  const _Flow(this.steps);

  final List<_Step> steps;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 8,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          _Box(steps[i]),
          if (i < steps.length - 1)
            const Icon(Icons.arrow_forward_rounded, color: RevizzColors.fox),
        ],
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box(this.step);

  final _Step step;

  @override
  Widget build(BuildContext context) {
    final (label, detail, color) = step;
    return Container(
      constraints: const BoxConstraints(minWidth: 84),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (detail.isNotEmpty)
            Text(
              detail,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
        ],
      ),
    );
  }
}

class _ScrumCycle extends StatelessWidget {
  const _ScrumCycle();

  @override
  Widget build(BuildContext context) => const _Flow([
    ('Backlog produit', 'géré par le PO', _blue),
    ('Sprint planning', 'quoi puis comment', _violet),
    ('Sprint', '≤ 1 mois · mêlée 15 min / jour', RevizzColors.success),
    ('Revue', 'améliore le produit', RevizzColors.fox),
    ('Rétro', 'améliore le processus', RevizzColors.night),
  ]);
}

class _PlanningChain extends StatelessWidget {
  const _PlanningChain();

  @override
  Widget build(BuildContext context) => const _Flow([
    ('1. PBS', 'livrables', RevizzColors.fox),
    ('2. WBS', 'tâches', _violet),
    ('3. Durées', 'j·h', _blue),
    ('4. RBS · CBS', 'ressources, coûts', RevizzColors.success),
    ('5. PERT · MPM', 'ordonnancement', RevizzColors.flame),
    ('6. GANTT', 'échéancier', RevizzColors.night),
  ]);
}

class _FiveProcesses extends StatelessWidget {
  const _FiveProcesses();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _violet, width: 2),
          ),
          child: const Column(
            children: [
              Text(
                'Surveillance et maîtrise (tout le long)',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8),
              _Flow([
                ('Démarrage', 'QUOI ?', RevizzColors.fox),
                ('Planification', 'QUAND ? QUI ? COMMENT ?', _blue),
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

/// Base for diagrams drawn with a [CustomPainter], with a fixed ratio.
class _Painted extends StatelessWidget {
  const _Painted(this.painter, {required this.label});

  final CustomPainter Function(Color ink) painter;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      label: label,
      child: AspectRatio(
        aspectRatio: 2,
        child: CustomPaint(painter: painter(ink)),
      ),
    );
  }
}

void _text(
  Canvas canvas,
  String text,
  Offset at,
  Color color, {
  Alignment align = Alignment.center,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w800),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final dx = at.dx - painter.width * (align.x + 1) / 2;
  final dy = at.dy - painter.height * (align.y + 1) / 2;
  painter.paint(canvas, Offset(dx, dy));
}

Paint _stroke(Color color) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = 4
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class _QcdTriangle extends StatelessWidget {
  const _QcdTriangle();

  @override
  Widget build(BuildContext context) =>
      _Painted(_TrianglePainter.new, label: 'Triangle qualité, coûts, délais');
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
      _stroke(RevizzColors.fox),
    );
    _text(canvas, 'Qualité / périmètre', top - const Offset(0, 14), _violet);
    _text(canvas, 'Coûts', left + const Offset(0, 14), _blue);
    _text(canvas, 'Délais', right + const Offset(0, 14), RevizzColors.success);
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.ink != ink;
}

/// Two crossing curves over time, with a caption for each.
class _CurvesPainter extends CustomPainter {
  _CurvesPainter(this.ink, {required this.curves, required this.xLabel});

  final Color ink;
  final List<(String, Color, Path Function(Size))> curves;
  final String xLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final axis = _stroke(ink.withValues(alpha: 0.4))..strokeWidth = 2;
    canvas
      ..drawLine(
        Offset(8, size.height - 18),
        Offset(size.width, size.height - 18),
        axis,
      )
      ..drawLine(Offset(8, size.height - 18), const Offset(8, 0), axis);
    for (var i = 0; i < curves.length; i++) {
      final (label, color, path) = curves[i];
      canvas.drawPath(path(size), _stroke(color));
      _text(
        canvas,
        label,
        Offset(i == 0 ? 16 : size.width - 4, 10),
        color,
        align: i == 0 ? Alignment.topLeft : Alignment.topRight,
      );
    }
    _text(
      canvas,
      xLabel,
      Offset(size.width, size.height),
      ink,
      align: Alignment.bottomRight,
    );
  }

  @override
  bool shouldRepaint(_CurvesPainter old) => old.ink != ink;
}

class _ProjectParadox extends StatelessWidget {
  const _ProjectParadox();

  @override
  Widget build(BuildContext context) => _Painted(
    (ink) => _CurvesPainter(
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
          _blue,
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

class _SCurve extends StatelessWidget {
  const _SCurve();

  @override
  Widget build(BuildContext context) => _Painted(
    (ink) => _CurvesPainter(
      ink,
      xLabel: 'temps →',
      curves: [
        (
          'Valeur planifiée (VP)',
          _blue,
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
