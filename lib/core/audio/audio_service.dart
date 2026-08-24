import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Sfx { hit, crit, victory, defeat, levelUp, loot, uiTap }

extension SfxAsset on Sfx {
  /// Asset paths under `assets/audio/`. Files are not shipped yet — the
  /// service degrades to silence rather than throwing when one is missing.
  String get asset => switch (this) {
        Sfx.hit => 'audio/hit.mp3',
        Sfx.crit => 'audio/crit.mp3',
        Sfx.victory => 'audio/victory.mp3',
        Sfx.defeat => 'audio/defeat.mp3',
        Sfx.levelUp => 'audio/level_up.mp3',
        Sfx.loot => 'audio/loot.mp3',
        Sfx.uiTap => 'audio/ui_tap.mp3',
      };
}

/// Pools a handful of players so overlapping combat hits do not cut each
/// other off, which is what happens with a single shared AudioPlayer.
class AudioService {
  AudioService({this.poolSize = 4});

  final int poolSize;

  // Players are created in init(), never in a field initializer — constructing
  // an AudioPlayer touches the platform plugin, which is absent in tests and
  // on unsupported hosts.
  final List<AudioPlayer> _sfxPool = [];
  AudioPlayer? _music;
  int _next = 0;

  bool _sfxEnabled = true;
  bool _musicEnabled = true;
  bool _initialised = false;

  bool get sfxEnabled => _sfxEnabled;
  bool get musicEnabled => _musicEnabled;

  /// False when the platform has no working audio plugin. The rest of the API
  /// stays callable and simply does nothing.
  bool get isAvailable => _initialised;

  static const _sfxKey = 'settings.sfx_enabled';
  static const _musicKey = 'settings.music_enabled';

  Future<void> init() async {
    if (_initialised) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      _sfxEnabled = prefs.getBool(_sfxKey) ?? true;
      _musicEnabled = prefs.getBool(_musicKey) ?? true;
    } catch (e) {
      if (kDebugMode) debugPrint('AudioService: could not read settings ($e)');
    }

    try {
      for (var i = 0; i < poolSize; i++) {
        final player = AudioPlayer();
        await player.setReleaseMode(ReleaseMode.stop);
        _sfxPool.add(player);
      }

      final music = AudioPlayer();
      await music.setReleaseMode(ReleaseMode.loop);
      _music = music;

      _initialised = true;
    } catch (e) {
      // No audio backend (test host, unsupported desktop target). The game
      // must still run — silence is an acceptable degradation.
      if (kDebugMode) debugPrint('AudioService: audio unavailable ($e)');
      _sfxPool.clear();
      _music = null;
      _initialised = false;
    }
  }

  Future<void> play(Sfx sfx) async {
    if (!_sfxEnabled || !_initialised || _sfxPool.isEmpty) return;

    final player = _sfxPool[_next];
    _next = (_next + 1) % _sfxPool.length;

    try {
      await player.stop();
      await player.play(AssetSource(sfx.asset));
    } catch (e) {
      // A missing or unreadable asset must never take down a battle screen.
      if (kDebugMode) debugPrint('AudioService: could not play ${sfx.asset} ($e)');
    }
  }

  Future<void> playMusic(String asset) async {
    final music = _music;
    if (!_musicEnabled || !_initialised || music == null) return;
    try {
      await music.play(AssetSource(asset));
    } catch (e) {
      if (kDebugMode) debugPrint('AudioService: could not play music $asset ($e)');
    }
  }

  Future<void> stopMusic() async => _music?.stop();

  Future<void> setSfxEnabled(bool value) async {
    _sfxEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sfxKey, value);
  }

  Future<void> setMusicEnabled(bool value) async {
    _musicEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_musicKey, value);
    if (!value) await stopMusic();
  }

  Future<void> dispose() async {
    for (final player in _sfxPool) {
      await player.dispose();
    }
    _sfxPool.clear();
    await _music?.dispose();
    _music = null;
    _initialised = false;
  }
}
