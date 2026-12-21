import 'dart:convert';
import 'dart:io';

import '../domain/backup.dart';

/// `REVIZZ1:` followed by gzipped JSON in base64: one line to copy.
///
/// The text comes back from the clipboard, so nothing in it is trusted:
/// sizes are bounded and the content is checked before use.
class TextBackupCodec implements BackupCodec {
  const TextBackupCodec();

  static const prefix = 'REVIZZ1:';

  /// Far above a real backup (about 40 kB after a year).
  static const maxTextLength = 2 * 1024 * 1024;
  static const maxJsonLength = 16 * 1024 * 1024;

  static const _notABackup = BackupException(
    'Ce texte n\'est pas une sauvegarde Revizz complète.',
  );

  @override
  String encode(Backup backup) {
    final json = jsonEncode({
      'madeAt': backup.madeAt.toIso8601String(),
      'data': backup.data,
    });
    return prefix + base64Encode(gzip.encode(utf8.encode(json)));
  }

  @override
  Backup decode(String text) {
    // Messaging apps may wrap a long line.
    final compact = text.replaceAll(RegExp(r'\s'), '');
    if (!compact.startsWith(prefix)) throw _notABackup;
    if (compact.length > maxTextLength) {
      throw const BackupException('Cette sauvegarde est trop grosse.');
    }
    try {
      final zipped = base64Decode(compact.substring(prefix.length));
      final json =
          jsonDecode(utf8.decode(_unzip(zipped))) as Map<String, dynamic>;
      return Backup(
        madeAt: DateTime.parse(json['madeAt'] as String),
        data: (json['data'] as Map<String, dynamic>).cast<String, String>().map(
          MapEntry.new,
        ),
      );
    } on BackupException {
      rethrow;
    } on Object {
      throw _notABackup;
    }
  }

  /// Stops as soon as the output is too big, against a "zip bomb".
  static List<int> _unzip(List<int> zipped) {
    final out = _BoundedSink(maxJsonLength);
    gzip.decoder.startChunkedConversion(out)
      ..add(zipped)
      ..close();
    return out.bytes;
  }
}

class _BoundedSink implements Sink<List<int>> {
  _BoundedSink(this.limit);

  final int limit;
  final List<int> bytes = [];

  @override
  void add(List<int> chunk) {
    if (bytes.length + chunk.length > limit) {
      throw const BackupException('Cette sauvegarde est trop grosse.');
    }
    bytes.addAll(chunk);
  }

  @override
  void close() {}
}
