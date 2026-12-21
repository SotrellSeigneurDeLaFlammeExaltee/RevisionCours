/// Why a pasted backup was refused, in words for the user.
class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Everything the app saved on the device, by storage key.
class Backup {
  const Backup({required this.madeAt, required this.data});

  final DateTime madeAt;
  final Map<String, String> data;
}

/// Storage that can be copied out and put back as a whole.
abstract class BackupStore {
  Future<Map<String, String>> exportAll();

  /// Replaces all saved data by [data], after checking every entry.
  ///
  /// Throws a [BackupException] and changes nothing if one is unreadable.
  Future<void> importAll(Map<String, String> data);
}

/// Turns a backup into a text the user can keep anywhere, and back.
abstract class BackupCodec {
  String encode(Backup backup);

  /// Throws a [BackupException] if [text] is not a valid backup.
  Backup decode(String text);
}
