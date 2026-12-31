import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import 'diagram_kit.dart';

/// The five UML relations, each drawn next to its meaning.
class UmlArrows extends StatelessWidget {
  const UmlArrows({super.key});

  static const _rows = [
    (UmlArrow.generalization, 'Généralisation', 'extends'),
    (UmlArrow.realization, 'Réalisation', 'implements'),
    (UmlArrow.dependency, 'Dépendance', 'paramètre, variable locale'),
    (UmlArrow.association, 'Association', 'attribut'),
    (UmlArrow.aggregation, 'Agrégation', 'la partie vit sans le tout'),
    (UmlArrow.composition, 'Composition', 'la partie meurt avec le tout'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (arrow, name, meaning) in _rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              CustomPaint(
                size: const Size(84, 22),
                painter: _UmlArrowPainter(
                  arrow,
                  Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: ' · $meaning'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      const DiagramCaption('Le losange est du côté du tout'),
    ],
  );
}

enum UmlArrow {
  generalization,
  realization,
  dependency,
  association,
  aggregation,
  composition,
}

class _UmlArrowPainter extends CustomPainter {
  _UmlArrowPainter(this.arrow, this.ink);

  final UmlArrow arrow;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final line = strokeOf(ink, 2);
    final triangle =
        arrow == UmlArrow.generalization || arrow == UmlArrow.realization;
    final diamond =
        arrow == UmlArrow.aggregation || arrow == UmlArrow.composition;
    final from = diamond ? 24.0 : 2.0;
    final to = size.width - (triangle ? 16 : 2);
    if (arrow == UmlArrow.realization || arrow == UmlArrow.dependency) {
      for (var x = from; x < to; x += 10) {
        canvas.drawLine(Offset(x, y), Offset((x + 5).clamp(0, to), y), line);
      }
    } else {
      canvas.drawLine(Offset(from, y), Offset(to, y), line);
    }
    if (triangle) {
      canvas.drawPath(
        Path()..addPolygon([
          Offset(size.width - 1, y),
          Offset(to, y - 8),
          Offset(to, y + 8),
        ], true),
        line,
      );
    }
    if (arrow == UmlArrow.dependency) {
      canvas.drawPath(
        Path()
          ..moveTo(to - 9, y - 6)
          ..lineTo(to, y)
          ..lineTo(to - 9, y + 6),
        line,
      );
    }
    if (diamond) {
      canvas.drawPath(
        Path()..addPolygon([
          Offset(2, y),
          Offset(13, y - 7),
          Offset(24, y),
          Offset(13, y + 7),
        ], true),
        arrow == UmlArrow.composition ? (Paint()..color = ink) : line,
      );
    }
  }

  @override
  bool shouldRepaint(_UmlArrowPainter old) =>
      old.ink != ink || old.arrow != arrow;
}

/// The three compartments of a class.
class UmlClass extends StatelessWidget {
  const UmlClass({super.key});

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: Theme.of(context).colorScheme.outline);
    Widget part(String text, {bool title = false}) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: title ? RevizzColors.fox.withValues(alpha: 0.2) : null,
        border: title ? null : Border(top: line),
      ),
      child: Text(
        text,
        textAlign: title ? TextAlign.center : TextAlign.start,
        style: TextStyle(
          fontFamily: title ? null : 'monospace',
          fontSize: title ? 16 : 13,
          height: 1.5,
          fontWeight: title ? FontWeight.w800 : null,
        ),
      ),
    );
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 270),
        decoration: BoxDecoration(border: Border.fromBorderSide(line)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            part('Compte', title: true),
            part('- solde : double\n# titulaire : String'),
            part('+ deposer(m : double) : void\n+ getSolde() : double'),
          ],
        ),
      ),
    );
  }
}

/// A row of memory cells, with an optional title above.
class _Cells extends StatelessWidget {
  const _Cells(this.cells, {this.color = diagramBlue, this.joined = true});

  final List<String> cells;
  final Color color;
  final bool joined;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (i, c) in cells.indexed) ...[
        if (i > 0 && !joined) const Icon(Icons.sync_alt_rounded, size: 16),
        Container(
          constraints: const BoxConstraints(minWidth: 34),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: joined ? null : BorderRadius.circular(8),
          ),
          child: Text(
            c,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ],
  );
}

/// A title, a drawing and a remark, stacked.
class _Entry extends StatelessWidget {
  const _Entry(this.title, this.child, this.remark);

  final String title;
  final Widget child;
  final String remark;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        FittedBox(fit: BoxFit.scaleDown, child: child),
        const SizedBox(height: 4),
        Text(
          remark,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class ListsCompared extends StatelessWidget {
  const ListsCompared({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      _Entry(
        'ArrayList',
        _Cells(['A', 'B', 'C', 'D', ' ']),
        'cases voisines : get(i) direct, insérer décale la suite',
      ),
      _Entry(
        'LinkedList',
        _Cells(['A', 'B', 'C', 'D'], color: diagramViolet, joined: false),
        'maillons liés : insérer change des liens, get(i) les suit un à un',
      ),
    ],
  );
}

class StackAndQueue extends StatelessWidget {
  const StackAndQueue({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      _Entry(
        'Pile (LIFO)',
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Cells(['1', '2', '3'], color: RevizzColors.fox),
            SizedBox(width: 6),
            Icon(Icons.swap_horiz_rounded),
            Text(' entre et sort par le sommet'),
          ],
        ),
        '3 est arrivé en dernier, il sort en premier',
      ),
      _Entry(
        'File (FIFO)',
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('sort '),
            Icon(Icons.arrow_back_rounded),
            SizedBox(width: 6),
            _Cells(['1', '2', '3']),
            SizedBox(width: 6),
            Icon(Icons.arrow_back_rounded),
            Text(' entre'),
          ],
        ),
        '1 est arrivé en premier, il sort en premier',
      ),
    ],
  );
}

/// Buckets of a hash table, with one collision.
class HashTable extends StatelessWidget {
  const HashTable({super.key});

  static const _buckets = [
    ['toto'],
    <String>[],
    ['lea', 'max'],
    ['zoe'],
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const DiagramFlow([
        ('clé', '"max"', RevizzColors.fox),
        ('h(clé) % 4', 'fonction de hachage', diagramViolet),
        ('indice 2', 'accès direct', diagramBlue),
      ]),
      const SizedBox(height: 10),
      for (final (i, keys) in _buckets.indexed)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '$i',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              if (keys.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('vide'),
                )
              else
                _Cells(keys, joined: false),
              if (keys.length > 1) const Flexible(child: Text('  ← collision')),
            ],
          ),
        ),
    ],
  );
}

/// Only the non-zero coefficients of a matrix are kept.
class SparseMatrix extends StatelessWidget {
  const SparseMatrix({super.key});

  static const _matrix = [
    [0, 0, 7, 0],
    [0, 0, 0, 0],
    [5, 0, 0, 9],
  ];

  @override
  Widget build(BuildContext context) {
    final faded = Theme.of(context).colorScheme.outline;
    return Column(
      children: [
        for (final row in _matrix)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final v in row)
                SizedBox(
                  width: 40,
                  height: 26,
                  child: Text(
                    '$v',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: v == 0 ? FontWeight.w400 : FontWeight.w900,
                      color: v == 0 ? faded : RevizzColors.flame,
                    ),
                  ),
                ),
            ],
          ),
        const Icon(Icons.arrow_downward_rounded, color: RevizzColors.fox),
        const SizedBox(height: 4),
        const FittedBox(
          fit: BoxFit.scaleDown,
          child: _Cells(['(1, 3, 7)', '(3, 1, 5)', '(3, 4, 9)']),
        ),
        const DiagramCaption('3 coefficients stockés au lieu de 12 cases'),
      ],
    );
  }
}

/// A decorated object seen as layers: the outermost runs first.
class DecoratorLayers extends StatelessWidget {
  const DecoratorLayers({super.key});

  @override
  Widget build(BuildContext context) {
    Widget layer(String name, Color color, [Widget? inside]) => Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
          if (inside != null) ...[const SizedBox(height: 6), inside],
        ],
      ),
    );
    return Column(
      children: [
        layer(
          'AvecSuppPoivron',
          RevizzColors.success,
          layer(
            'AvecSuppFromage',
            RevizzColors.gold,
            layer('Margherita', RevizzColors.flame),
          ),
        ),
        const DiagramCaption(
          'Même interface partout : chaque couche appelle celle du dedans',
        ),
      ],
    );
  }
}

/// The legal norms, the strongest on top.
class NormsPyramid extends StatelessWidget {
  const NormsPyramid({super.key});

  static const _norms = [
    ('Constitution', RevizzColors.flame),
    ('Droit international', RevizzColors.fox),
    ('Droit de l\'UE (RGPD, DSA)', diagramViolet),
    ('Lois', diagramBlue),
    ('Règlements (décrets, arrêtés)', RevizzColors.night),
  ];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, (name, color)) in _norms.indexed)
        FractionallySizedBox(
          widthFactor: 0.52 + i * 0.12,
          child: Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      const DiagramCaption('Chaque étage respecte ceux du dessus'),
    ],
  );
}
