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

    static Future<void> initialize() async {
        final existingInitialization = _initialization;
        if (existingInitialization != null) {
            try {
                await existingInitialization;
            } catch (_) {
                // A later user interaction will retry initialization.
            }
            return;
        }

        final initialization = _startBackgroundMusic();
        _initialization = initialization;
        try {
            await initialization;
        } catch (_) {
            // Browsers may reject audio until the next user gesture. Allow a
            // later interaction to retry without blocking application startup.
            _initialization = null;
        }
    }


    static Future<void> _startBackgroundMusic() async {
        await _backgroundMusicPlayer.play(
            AssetSource('audio/music/background_music.mp3'),
        );
        await _backgroundMusicPlayer.setReleaseMode(ReleaseMode.loop);
    }

    static Future<void> setBackgroundMusicEnabled(bool enabled) async {
        _backgroundMusicEnabled = enabled;
        if (enabled) {
            await initialize();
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
