/// Building blocks shared by the diagrams of the course sheets.
library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';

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

const diagramBlue = Color(0xFF3B82F6);
const diagramViolet = Color(0xFFA855F7);

typedef DiagramStep = (String label, String detail, Color color);

/// Steps joined by arrows, wrapping on narrow screens.
class DiagramFlow extends StatelessWidget {
  const DiagramFlow(this.steps, {super.key});

  final List<DiagramStep> steps;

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

  final DiagramStep step;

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

/// Base for diagrams drawn with a [CustomPainter], with a fixed ratio.
class PaintedDiagram extends StatelessWidget {
  const PaintedDiagram(
    this.painter, {
    required this.label,
    this.aspectRatio = 2,
    super.key,
  });

  final CustomPainter Function(Color ink) painter;
  final String label;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      label: label,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: CustomPaint(painter: painter(ink)),
      ),
    );
  }
}

TextStyle _labelStyle([double size = 13]) => TextStyle(
  fontFamily: 'Roboto',
  fontSize: size,
  fontWeight: FontWeight.w800,
);

void paintText(
  Canvas canvas,
  String text,
  Offset at,
  Color color, {
  Alignment align = Alignment.center,
  double size = 13,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: _labelStyle(size).copyWith(color: color),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final dx = at.dx - painter.width * (align.x + 1) / 2;
  final dy = at.dy - painter.height * (align.y + 1) / 2;
  painter.paint(canvas, Offset(dx, dy));
}

Paint strokeOf(Color color, [double width = 4]) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Two crossing curves over time, with a caption for each.
class CurvesPainter extends CustomPainter {
  CurvesPainter(this.ink, {required this.curves, required this.xLabel});

  final Color ink;
  final List<(String, Color, Path Function(Size))> curves;
  final String xLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final axis = strokeOf(ink.withValues(alpha: 0.4))..strokeWidth = 2;
    canvas
      ..drawLine(
        Offset(8, size.height - 18),
        Offset(size.width, size.height - 18),
        axis,
      )
      ..drawLine(Offset(8, size.height - 18), const Offset(8, 0), axis);
    for (var i = 0; i < curves.length; i++) {
      final (label, color, path) = curves[i];
      canvas.drawPath(path(size), strokeOf(color));
      paintText(
        canvas,
        label,
        Offset(i == 0 ? 16 : size.width - 4, 10),
        color,
        align: i == 0 ? Alignment.topLeft : Alignment.topRight,
      );
    }
    paintText(
      canvas,
      xLabel,
      Offset(size.width, size.height),
      ink,
      align: Alignment.bottomRight,
    );
  }

  @override
  bool shouldRepaint(CurvesPainter old) => old.ink != ink;
}

/// A node of a [DiagramGraph], placed by fractions of the width and height.
typedef GraphNode = ({String label, double x, double y, Color color});

/// An arrow from node [from] to node [to]; a node may point to itself.
typedef GraphEdge = ({int from, int to, String label});

/// Nodes joined by arrows or lines: trees, automata, networks.
class DiagramGraph extends StatelessWidget {
  const DiagramGraph({
    required this.nodes,
    required this.edges,
    required this.label,
    this.caption,
    this.directed = true,
    this.aspectRatio = 2,
    super.key,
  });

  final List<GraphNode> nodes;
  final List<GraphEdge> edges;

  /// What a screen reader says of the drawing.
  final String label;
  final String? caption;
  final bool directed;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PaintedDiagram(
        (ink) => _GraphPainter(ink, this),
        label: label,
        aspectRatio: aspectRatio,
      ),
      if (caption != null) DiagramCaption(caption!),
    ],
  );
}

class _GraphPainter extends CustomPainter {
  _GraphPainter(this.ink, this.graph);

  final Color ink;
  final DiagramGraph graph;

  static const _height = 32.0;

  @override
  void paint(Canvas canvas, Size size) {
    final boxes = [
      for (final n in graph.nodes)
        Rect.fromCenter(
          center: Offset(n.x * size.width, n.y * size.height),
          width: max(_height, 14 + _widthOf(n.label)),
          height: _height,
        ),
    ];
    for (final e in graph.edges) {
      if (e.from == e.to) {
        _loop(canvas, boxes[e.from], e.label, size);
      } else {
        // Two opposite arrows bend away from each other.
        final twoWay = graph.edges.any((o) => o.from == e.to && o.to == e.from);
        _arrow(canvas, boxes[e.from], boxes[e.to], e.label, twoWay ? 18 : 0);
      }
    }
    for (final (i, n) in graph.nodes.indexed) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(boxes[i], const Radius.circular(_height / 2)),
        Paint()..color = n.color,
      );
      paintText(canvas, n.label, boxes[i].center, Colors.white);
    }
  }

  void _arrow(Canvas canvas, Rect a, Rect b, String label, double bend) {
    final way = b.center - a.center;
    final side = Offset(way.dy, -way.dx) / way.distance;
    final start = _edge(a, way, 2) + side * (bend / 2);
    final end = _edge(b, -way, 5) + side * (bend / 2);
    final middle = Offset.lerp(start, end, 0.5)! + side * bend;
    canvas.drawPath(
      Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(middle.dx, middle.dy, end.dx, end.dy),
      strokeOf(ink.withValues(alpha: 0.55), 2.5),
    );
    if (graph.directed) arrowHead(canvas, end, end - middle, ink);
    if (label.isEmpty) return;
    final up = side.dy > 0 && bend == 0 ? -side : side;
    paintText(
      canvas,
      label,
      Offset.lerp(start, end, 0.5)! +
          up * (bend / 2 + 11 + up.dx.abs() * _widthOf(label) / 2),
      ink,
      size: 12,
    );
  }

  void _loop(Canvas canvas, Rect box, String label, Size size) {
    final up = box.center.dy < size.height / 2 ? -1 : 1;
    final y = box.center.dy + up * _height / 2;
    final from = Offset(box.center.dx - 10, y);
    final to = Offset(box.center.dx + 10, y + up * 3);
    canvas.drawPath(
      Path()
        ..moveTo(from.dx, from.dy)
        ..cubicTo(
          from.dx - 18,
          from.dy + up * 34,
          to.dx + 18,
          to.dy + up * 34,
          to.dx,
          to.dy,
        ),
      strokeOf(ink.withValues(alpha: 0.55), 2.5),
    );
    arrowHead(canvas, to, Offset(-8, -up * 18), ink);
    paintText(canvas, label, Offset(box.center.dx, y + up * 38), ink, size: 12);
  }

  /// Where the line towards [way] leaves [box], [gap] pixels further.
  static Offset _edge(Rect box, Offset way, double gap) {
    final fx = way.dx == 0 ? double.infinity : box.width / 2 / way.dx.abs();
    final fy = way.dy == 0 ? double.infinity : box.height / 2 / way.dy.abs();
    return box.center + way * min(fx, fy) + way / way.distance * gap;
  }

  static double _widthOf(String label) => (TextPainter(
    text: TextSpan(text: label, style: _labelStyle()),
    textDirection: TextDirection.ltr,
  )..layout()).width;

  @override
  bool shouldRepaint(_GraphPainter old) => old.ink != ink || old.graph != graph;
}

/// A filled arrow tip at [at], pointing along [way].
void arrowHead(Canvas canvas, Offset at, Offset way, Color color) {
  final unit = way / way.distance;
  final side = Offset(-unit.dy, unit.dx);
  canvas.drawPath(
    Path()..addPolygon([
      at + unit * 3,
      at - unit * 7 + side * 5,
      at - unit * 7 - side * 5,
    ], true),
    Paint()..color = color.withValues(alpha: 0.75),
  );
}

/// One centered line under a drawing.
class DiagramCaption extends StatelessWidget {
  const DiagramCaption(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontWeight: FontWeight.w700),
    ),
  );
}

/// A small table with a colored header.
class DiagramTable extends StatelessWidget {
  const DiagramTable({
    required this.header,
    required this.rows,
    this.color = diagramBlue,
    this.caption,
    super.key,
  });

  final List<String> header;
  final List<List<String>> rows;
  final Color color;
  final String? caption;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder.symmetric(
          inside: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            children: [for (final h in header) _cell(h, header: true)],
          ),
          for (final row in rows)
            TableRow(children: [for (final c in row) _cell(c)]),
        ],
      ),
      if (caption != null) DiagramCaption(caption!),
    ],
  );

  static Widget _cell(String text, {bool header = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 13,
        color: header ? Colors.white : null,
        fontWeight: header ? FontWeight.w800 : FontWeight.w600,
      ),
    ),
  );
}
