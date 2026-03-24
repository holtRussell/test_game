import 'dart:math';
import 'package:audioplayers/audioplayers.dart';

class SoundManager {
  SoundManager._();
  static final SoundManager instance = SoundManager._();

  final AudioPlayer _tapPlayer = AudioPlayer();
  bool _isMuted = false;
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    await _tapPlayer.setReleaseMode(ReleaseMode.stop);
    await _tapPlayer.setVolume(0.5);
    _isInitialized = true;
  }

  bool get isMuted => _isMuted;

  void toggleMute() {
    _isMuted = !_isMuted;
  }

  void setMuted(bool muted) {
    _isMuted = muted;
  }

  Future<void> playTap() async {
    if (_isMuted || !_isInitialized) return;

    try {
      final variant = Random().nextInt(3) + 1;
      await _tapPlayer.play(AssetSource('sounds/tap$variant.mp3'));
    } catch (e) {
      // Silently fail if sound file doesn't exist
    }
  }

  Future<void> playPurchase() async {
    if (_isMuted || !_isInitialized) return;

    try {
      await _tapPlayer.play(AssetSource('sounds/purchase.mp3'));
    } catch (e) {
      // Silently fail if sound file doesn't exist
    }
  }

  Future<void> playUnlock() async {
    if (_isMuted || !_isInitialized) return;

    try {
      await _tapPlayer.play(AssetSource('sounds/unlock.mp3'));
    } catch (e) {
      // Silently fail if sound file doesn't exist
    }
  }

  void dispose() {
    _tapPlayer.dispose();
  }
}
