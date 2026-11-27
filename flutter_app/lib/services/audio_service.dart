import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> playDiceSound() async {
    await _player.stop();
    await _player.play(
      AssetSource('rolldice.mp3'),
    );
  }

  static Future<void> playCardSound() async {
    await _player.stop();
    await _player.play(
      AssetSource('opencard.mp3'),
    );
  }
}