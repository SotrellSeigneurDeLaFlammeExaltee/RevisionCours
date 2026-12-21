/// What the user found wrong in a question.
enum ReportReason {
  wrongAnswer('La réponse me semble fausse'),
  unclear('L\'énoncé n\'est pas clair'),
  refused('Ma réponse aurait dû être acceptée'),
  typo('Il y a une faute ou un affichage cassé');

  const ReportReason(this.label);

  final String label;
}

/// One question to check, kept on the device until the user shares it.
class ContentReport {
  const ContentReport({
    required this.exerciseId,
    required this.question,
    required this.reason,
    required this.at,
    this.comment = '',
  });

  static const maxComment = 300;

  final String exerciseId;
  final String question;
  final ReportReason reason;
  final DateTime at;
  final String comment;

  Map<String, dynamic> toJson() => {
    'id': exerciseId,
    'question': question,
    'reason': reason.name,
    'at': at.toIso8601String(),
    'comment': comment,
  };

  factory ContentReport.fromJson(Map<String, dynamic> json) => ContentReport(
    exerciseId: json['id'] as String,
    question: json['question'] as String,
    reason: ReportReason.values.byName(json['reason'] as String),
    at: DateTime.parse(json['at'] as String),
    comment: json['comment'] as String,
  );
}

/// The reports not shared yet.
class ReportBook {
  const ReportBook([this.reports = const []]);

  final List<ContentReport> reports;

  int get length => reports.length;
  bool get isEmpty => reports.isEmpty;

  /// A second report on the same question replaces the first.
  ReportBook add(ContentReport report) => ReportBook([
    for (final r in reports)
      if (r.exerciseId != report.exerciseId) r,
    report,
  ]);

  /// The text to paste to whoever maintains the courses.
  String toText(String packVersion) => [
    'Signalements Revizz (cours $packVersion)',
    for (final r in reports)
      [
        '- ${r.exerciseId} : ${r.reason.label}',
        '  Question : ${r.question.replaceAll('\n', ' ')}',
        if (r.comment.isNotEmpty) '  Note : ${r.comment}',
      ].join('\n'),
  ].join('\n');

  Map<String, dynamic> toJson() => {
    'reports': [for (final r in reports) r.toJson()],
  };

  factory ReportBook.fromJson(Map<String, dynamic> json) => ReportBook([
    for (final r in json['reports'] as List<dynamic>)
      ContentReport.fromJson(r as Map<String, dynamic>),
  ]);
}
