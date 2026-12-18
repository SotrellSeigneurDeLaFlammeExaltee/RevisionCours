/// The short sounds of the app.
enum Sfx {
  correct('correct'),
  wrong('wrong'),
  combo('combo'),
  complete('complete'),
  chest('chest'),
  levelUp('level_up'),
  streak('streak');

  const Sfx(this.file);

  /// File name in assets/sounds, without extension.
  final String file;
}

/// Plays sounds; the app never waits for one and never fails because of one.
abstract interface class SoundPlayer {
  Future<void> play(Sfx sfx);
}

/// No sound: for tests, and when the user turns sounds off.
class SilentPlayer implements SoundPlayer {
  const SilentPlayer();

  @override
  Future<void> play(Sfx sfx) async {}
}
