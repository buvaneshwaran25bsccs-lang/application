import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Manages background music and sound effects for DinoDig.
/// Uses built-in SystemSound + HapticFeedback out of the box,
/// and can be connected to `audioplayers` with custom MP3/WAV assets.
class SoundState extends ChangeNotifier {
  bool _musicEnabled = true;
  bool _sfxEnabled = true;
  double _volume = 0.8;

  bool get musicEnabled => _musicEnabled;
  bool get sfxEnabled => _sfxEnabled;
  double get volume => _volume;

  void toggleMusic(bool value) {
    _musicEnabled = value;
    notifyListeners();
  }

  void toggleSfx(bool value) {
    _sfxEnabled = value;
    notifyListeners();
  }

  void setVolume(double value) {
    _volume = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  void playButtonClick() {
    if (!_sfxEnabled) return;
    SystemSound.play(SystemSoundType.click);
  }

  void playBrushSound() {
    if (!_sfxEnabled) return;
    HapticFeedback.selectionClick();
    SystemSound.play(SystemSoundType.click);
  }

  void playDiscoverySound() {
    if (!_sfxEnabled) return;
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
  }
}
