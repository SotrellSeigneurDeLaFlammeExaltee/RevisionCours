/// A version of the app, `1.2.3`. Anything else is refused.
class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  /// Null when [value] is not a version, with or without its leading `v`.
  static AppVersion? tryParse(String value) {
    final m = RegExp(r'^v?(\d{1,4})\.(\d{1,4})\.(\d{1,4})$').firstMatch(value);
    if (m == null) return null;
    return AppVersion(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  }

  @override
  int compareTo(AppVersion other) => [
    major.compareTo(other.major),
    minor.compareTo(other.minor),
    patch.compareTo(other.patch),
  ].firstWhere((c) => c != 0, orElse: () => 0);

  bool isNewerThan(AppVersion other) => compareTo(other) > 0;

  @override
  String toString() => '$major.$minor.$patch';
}

/// Tells which version of the app was published last.
abstract class AppReleaseSource {
  /// Null when unreachable.
  Future<AppVersion?> latest();

  /// Where [version] can be downloaded.
  Uri downloadOf(AppVersion version);
}

/// Opens a link outside the app.
abstract class LinkOpener {
  Future<bool> open(Uri link);
}
