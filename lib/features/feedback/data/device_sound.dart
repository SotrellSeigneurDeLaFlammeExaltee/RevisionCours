import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../domain/sound.dart';

/// Plays the bundled sounds, one low-latency player per sound.
class DeviceSoundPlayer implements SoundPlayer {
  DeviceSoundPlayer({required this.enabled});

  /// Read at each play, so the setting applies at once.
  final bool Function() enabled;
  final _players = <Sfx, AudioPlayer>{};

  @override
  Future<void> play(Sfx sfx) async {
    if (!enabled()) return;
    try {
      final player = _players.putIfAbsent(
        sfx,
        () => AudioPlayer()..setPlayerMode(PlayerMode.lowLatency),
      );
      await player.stop();
      await player.play(AssetSource('sounds/${sfx.file}.wav'), volume: 0.8);
    } on Object catch (e) {
      debugPrint('Son non joué : $e');
    }
  }
}
