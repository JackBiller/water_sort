import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class AudioManager extends ChangeNotifier {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _isSoundEnabled = true;
  bool get isSoundEnabled => _isSoundEnabled;

  static const String _soundKey = 'is_sound_enabled';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isSoundEnabled = prefs.getBool(_soundKey) ?? true;
    _player.setReleaseMode(ReleaseMode.loop);
    
    if (_isSoundEnabled) {
      await _play();
    }
  }

  Future<void> toggleSound() async {
    _isSoundEnabled = !_isSoundEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, _isSoundEnabled);

    if (_isSoundEnabled) {
      await _play();
    } else {
      await _stop();
    }
    notifyListeners();
  }

  Future<void> _play() async {
    try {
      if (_player.state != PlayerState.playing) {
        await _player.play(AssetSource('songtrack.mp3'));
      }
    } catch (e) {
      debugPrint('Error playing audio: $e');
    }
  }

  Future<void> _stop() async {
    await _player.stop();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
