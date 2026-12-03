import 'package:audioplayers/audioplayers.dart';

class AppAudio {
    AppAudio._();

    static final AudioPlayer _backgroundMusicPlayer = AudioPlayer();
    static final AudioPlayer _soundEffectsPlayer = AudioPlayer();
    static Future<void>? _initialization;
    static bool _backgroundMusicEnabled = true;
    static bool _soundEffectsEnabled = true;

    static bool get backgroundMusicEnabled => _backgroundMusicEnabled;
    static bool get soundEffectsEnabled => _soundEffectsEnabled;

    static Future<void> initialize() {
        return _initialization ??= _startBackgroundMusic();
    }


    static Future<void> _startBackgroundMusic() async {
        await _backgroundMusicPlayer.setReleaseMode(ReleaseMode.loop);
        await _backgroundMusicPlayer.play(
            AssetSource('audio/music/background_music.mp3'),
        );
    }

    static Future<void> setBackgroundMusicEnabled(bool enabled) async {
        _backgroundMusicEnabled = enabled;
        if (enabled) {
            await _backgroundMusicPlayer.resume();
        } else {
            await _backgroundMusicPlayer.pause();
        }
    }

    static void setSoundEffectsEnabled(bool enabled) {
        _soundEffectsEnabled = enabled;
    }

    static Future<void> playCorrectAnswer() async {
        if (!_soundEffectsEnabled) return;

        await _soundEffectsPlayer.stop();
        await _soundEffectsPlayer.play(
            AssetSource('audio/sounds/correct_answer.mp3'),
        );
    }
}