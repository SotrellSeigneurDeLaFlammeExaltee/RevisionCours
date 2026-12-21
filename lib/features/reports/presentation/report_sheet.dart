import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../content/domain/exercise.dart';
import '../domain/content_report.dart';

/// Small button to say that something is wrong in [exercise].
class ReportButton extends ConsumerWidget {
  const ReportButton(this.exercise, {super.key});

  final Exercise exercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: 'Signaler une erreur',
    icon: const Icon(Icons.flag_outlined),
    onPressed: () async {
      final messenger = ScaffoldMessenger.of(context);
      final report = await showModalBottomSheet<ContentReport>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _ReportSheet(exercise, now: ref.read(clockProvider)()),
      );
      if (report == null) return;
      await ref.read(reportsProvider.notifier).add(report);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Noté ! Tu pourras l\'envoyer depuis les réglages.'),
        ),
      );
    },
  );
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet(this.exercise, {required this.now});

  final Exercise exercise;
  final DateTime now;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _comment = TextEditingController();
  ReportReason _reason = ReportReason.wrongAnswer;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _send() => Navigator.of(context).pop(
    ContentReport(
      exerciseId: widget.exercise.id,
      question: widget.exercise.text,
      reason: _reason,
      at: widget.now,
      comment: _comment.text.trim(),
    ),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Qu\'est-ce qui cloche ?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          RadioGroup<ReportReason>(
            groupValue: _reason,
            onChanged: (r) => setState(() => _reason = r ?? _reason),
            child: Column(
              children: [
                for (final r in ReportReason.values)
                  RadioListTile(
                    value: r,
                    title: Text(r.label),
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
          TextField(
            controller: _comment,
            maxLength: ContentReport.maxComment,
            maxLines: 3,
            minLines: 1,
            decoration: const InputDecoration(
              labelText: 'Précision (facultatif)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(onPressed: _send, child: const Text('Signaler')),
        ],
      ),
    ),
  );
}
