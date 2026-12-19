import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme.dart';
import '../../content/presentation/content_widgets.dart';
import '../../session/presentation/exercise_views.dart';
import '../domain/sql.dart';

/// Write a query on a practice database, try it, then submit it.
class SqlQueryView extends ConsumerStatefulWidget {
  const SqlQueryView(this.exercise, {required this.onAnswered, super.key});

  final SqlQueryExercise exercise;
  final ValueChanged<bool> onAnswered;

  @override
  ConsumerState<SqlQueryView> createState() => _SqlQueryViewState();
}

class _SqlQueryViewState extends ConsumerState<SqlQueryView> {
  final _input = TextEditingController();
  SqlResult? _result;
  String? _error;
  bool? _correct;
  SqlResult? _expected;

  SqlEngine get _engine => ref.read(sqlEngineProvider);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// Runs the query; null (and an error on screen) when it fails.
  SqlResult? _run() {
    try {
      final r = _engine.run(widget.exercise.setup, _input.text);
      setState(() {
        _result = r;
        _error = null;
      });
      return r;
    } on SqlError catch (e) {
      setState(() {
        _result = null;
        _error = e.message;
      });
      return null;
    }
  }

  void _submit() {
    final e = widget.exercise;
    final actual = _run();
    // A query that does not run is not graded: fix it and try again.
    if (actual == null) return;
    final expected = _engine.run(e.setup, e.expected);
    final correct = SqlJudge.same(expected, actual, ordered: e.ordered);
    setState(() {
      _correct = correct;
      _expected = expected;
    });
    widget.onAnswered(correct);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final done = _correct != null;
    final empty = _input.text.trim().isEmpty;
    final color = switch (_correct) {
      true => RevizzColors.success,
      false => RevizzColors.error,
      null => RevizzColors.fox,
    };
    return QuestionLayout(
      text: e.question,
      caption: 'Écris la requête',
      diagram: e.diagram,
      code: e.code,
      answers: [
        _Tables(_engine.tables(e.setup)),
        TextField(
          key: const ValueKey('sql-input'),
          controller: _input,
          enabled: !done,
          autocorrect: false,
          enableSuggestions: false,
          minLines: 3,
          maxLines: 8,
          maxLength: SqlGuard.maxLength,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(fontFamily: 'monospace', fontSize: 15),
          decoration: InputDecoration(
            hintText: 'SELECT …',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: color, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: color, width: 2),
            ),
          ),
        ),
        if (!done)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: empty ? null : _run,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Tester'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: empty ? null : _submit,
                  child: const Text('Valider'),
                ),
              ),
            ],
          ),
        if (_error case final error?)
          Text(
            error,
            style: const TextStyle(
              color: RevizzColors.error,
              fontWeight: FontWeight.w700,
            ),
          ),
        if (_result case final r?) ResultTable(r, title: 'Ton résultat'),
        if (_correct == false && _expected != null) ...[
          ResultTable(_expected!, title: 'Résultat attendu'),
          const Text(
            'Une correction possible :',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          CodeBlock(e.expected),
        ],
      ],
    );
  }
}

/// The tables of the database, folded by default.
class _Tables extends StatelessWidget {
  const _Tables(this.tables);

  final Map<String, List<String>> tables;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: ExpansionTile(
      leading: const Icon(Icons.table_chart_outlined),
      title: Text('Tables de la base (${tables.length})'),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: name, value: columns) in tables.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: name,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  TextSpan(text: ' (${columns.join(', ')})'),
                ],
              ),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ),
      ],
    ),
  );
}

/// Rows of a result, scrollable sideways.
class ResultTable extends StatelessWidget {
  const ResultTable(this.result, {required this.title, super.key});

  static const shown = 15;

  final SqlResult result;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = result.rows.take(shown).toList();
    Widget cell(Object? v, {bool head = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Text(
        v == null ? 'NULL' : '$v',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          fontWeight: head ? FontWeight.w900 : FontWeight.w400,
          color: v == null ? theme.colorScheme.outline : null,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title · ${result.rows.length} ligne${result.rows.length > 1 ? 's' : ''}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            border: TableBorder.all(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: RevizzColors.fox.withValues(alpha: 0.12),
                ),
                children: [for (final c in result.columns) cell(c, head: true)],
              ),
              for (final r in rows)
                TableRow(children: [for (final v in r) cell(v)]),
            ],
          ),
        ),
        if (result.rows.length > shown)
          Text('… et ${result.rows.length - shown} autres lignes'),
      ],
    );
  }
}
