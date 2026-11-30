import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  AudioManager._internal() {
    _configurePlayers();
  }
  static final AudioManager instance = AudioManager._internal();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool musicEnabled = true;
  bool sfxEnabled = true;

  String? _currentMusicAsset;

  // declaración de los sonidos dentro de assets
  static const String menuMusic = 'menu.mp3';
  static const String gameMusic = 'game.mp3';
  static const String settingsMusic = 'settings.mp3';

  static const String buttonSfx = 'button.wav';
  static const String victorySfx = 'victoria.wav';
  static const String defeatSfx = 'derrota.wav';

  Future<void> _configurePlayers() async {
    const noFocusAndroid = AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    );

    final context = AudioContext(android: noFocusAndroid);

    await _bgmPlayer.setAudioContext(context);
    await _sfxPlayer.setAudioContext(context);
  }

  Future<void> playMusic(String assetName) async {
    if (!musicEnabled) {
      _currentMusicAsset = assetName;
      return;
    }

    // si ya está sonando esa canción no se reinicia
    if (_currentMusicAsset == assetName &&
        _bgmPlayer.state == PlayerState.playing) {
      return;
    }

    // la música actual se guarda y se reproduce en bucle
    _currentMusicAsset = assetName;
    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgmPlayer.play(AssetSource(assetName));
  }

  Future<void> stopMusic() async {
    _currentMusicAsset = null;
    await _bgmPlayer.stop();
  }

  // para los ajustes
  Future<void> setMusicEnabled(bool enabled) async {
    musicEnabled = enabled;
    if (!musicEnabled) {
      await _bgmPlayer.stop();
    } else if (_currentMusicAsset != null) {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.play(AssetSource(_currentMusicAsset!));
    }
  }

  Future<void> playSfx(String assetName) async {
    if (!sfxEnabled) return;
    await _sfxPlayer.stop();
    await _sfxPlayer.play(AssetSource(assetName));
  }

  Future<void> playButton() => playSfx(buttonSfx);
  Future<void> playVictory() => playSfx(victorySfx);
  Future<void> playDefeat() => playSfx(defeatSfx);
}