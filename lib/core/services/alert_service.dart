import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Beep + vibration used to remind the guard to scan before a window closes.
class AlertService {
  AudioPlayer? _player;

  /// Plays the alert beep and vibrates. Never throws (no audio is not fatal).
  Future<void> beep() async {
    HapticFeedback.heavyImpact();
    try {
      final p = _player ??= AudioPlayer()..setReleaseMode(ReleaseMode.stop);
      await p.stop();
      await p.play(AssetSource('sounds/notification sound 2.wav'), volume: 1);
    } catch (e) {
      debugPrint('Alert sound failed: $e');
    }
  }

  void dispose() => _player?.dispose();
}
