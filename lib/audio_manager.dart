import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  late AudioPlayer backgroundPlayer;
  final AudioPlayer coinPlayer = AudioPlayer();
  final AudioPlayer jumpPlayer = AudioPlayer();

  bool isMuted = false;
  double volume = 0.3; // Mặc định nhạc nền

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    isMuted = prefs.getBool('isMuted') ?? false;
    volume = prefs.getDouble('volume') ?? 0.3;

    // Nhạc nền
    backgroundPlayer = AudioPlayer();
    await backgroundPlayer.setReleaseMode(ReleaseMode.loop);
    await backgroundPlayer.setVolume(isMuted ? 0 : volume);
    await backgroundPlayer.play(AssetSource('audio/music.mp3'));

    // Preload coin và jump
    await coinPlayer.setVolume(isMuted ? 0 : 0.7);
    await jumpPlayer.setVolume(isMuted ? 0 : 0.7);
  }

  void playCoin() async {
    if (isMuted) return;
    try {
      await coinPlayer.stop();
      await coinPlayer.play(AssetSource('audio/coin.mp3'));
    } catch (e) {
      print("Error playing coin: $e");
    }
  }

  void playJump() async {
    if (isMuted) return;
    try {
      await jumpPlayer.stop();
      await jumpPlayer.play(AssetSource('audio/jump.mp3'));
    } catch (e) {
      print("Error playing jump: $e");
    }
  }

  void stopMusic() {
    backgroundPlayer.stop();
  }

  Future<void> setVolume(double newVolume) async {
    volume = newVolume;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('volume', volume);

    if (!isMuted) {
      await backgroundPlayer.setVolume(volume);
      await coinPlayer.setVolume(0.7);
      await jumpPlayer.setVolume(0.7);
    }
  }

  Future<void> toggleMute() async {
    isMuted = !isMuted;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isMuted', isMuted);

    await backgroundPlayer.setVolume(isMuted ? 0 : volume);
    await coinPlayer.setVolume(isMuted ? 0 : 0.4);
    await jumpPlayer.setVolume(isMuted ? 0 : 0.7);
  }
}
