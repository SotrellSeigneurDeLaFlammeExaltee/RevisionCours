/// A pack as downloaded or cached: raw bytes and their Ed25519 signature.
class SignedPack {
  const SignedPack(this.body, this.signature);

  final List<int> body;
  final List<int> signature;
}

/// Where new packs come from (the GitHub repository, over HTTPS).
abstract class RemotePackSource {
  /// The latest signed pack, or null when unreachable.
  Future<SignedPack?> fetch();
}

/// Where the last accepted pack is kept on the device.
abstract class PackCache {
  Future<SignedPack?> read();
  Future<void> write(SignedPack pack);
}

/// Checks that a pack was signed with the project's private key.
abstract class PackVerifier {
  Future<bool> verify(SignedPack pack);
}

/// Pack versions: `2026-12-16`, or `2026-12-16.2` for a later revision
/// the same day. Anything else is refused.
class PackVersion implements Comparable<PackVersion> {
  PackVersion._(this.date, this.revision);

  factory PackVersion.parse(String value) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?:\.(\d{1,4}))?$')
        .firstMatch(value);
    if (m == null) throw FormatException('Version de pack invalide : $value');
    return PackVersion._('${m[1]}-${m[2]}-${m[3]}', int.parse(m[4] ?? '0'));
  }

  final String date;
  final int revision;

  @override
  int compareTo(PackVersion other) {
    final byDate = date.compareTo(other.date);
    return byDate != 0 ? byDate : revision.compareTo(other.revision);
  }

  bool isNewerThan(PackVersion other) => compareTo(other) > 0;
}
