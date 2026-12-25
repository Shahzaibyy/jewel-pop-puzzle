import 'dart:async';

import 'package:flame_audio/flame_audio.dart';

import '../../core/logging/app_logger.dart';

/// Sound effects. Files live in assets/audio/ (made by tool/audio/make_audio.py).
enum Sfx {
  toTray('to_tray'),
  land('land_1'), // pitched up through land_7 by combo
  sorted('sorted'),
  crack('crack'),
  stoneBreak('stone_break'),
  crush('crush_1'), // crush_1..3 rotate
  refuse('refuse'),
  button('button'),
  heartbeat('heartbeat'),
  danger('danger'),
  comboRise('combo_rise'),
  start('start'),
  win('win'),
  lose('lose');

  const Sfx(this.file);
  final String file;
}

/// Audio abstraction; the game only depends on this interface.
abstract interface class AudioService {
  Future<void> init();

  /// [variant] picks a pitched/alternate take (land combo step, crush take).
  void play(Sfx sfx, {int variant = 0, double volume = 1});
  void startMusic();
  void stopMusic();
  set soundEnabled(bool value);
  set musicEnabled(bool value);
  void dispose();
}

/// No-op implementation for tests.
class SilentAudioService implements AudioService {
  @override
  Future<void> init() async {}

  @override
  void play(Sfx sfx, {int variant = 0, double volume = 1}) {}

  @override
  void startMusic() {}

  @override
  void stopMusic() {}

  @override
  set soundEnabled(bool value) {}

  @override
  set musicEnabled(bool value) {}

  @override
  void dispose() {}
}

/// flame_audio implementation: every effect is a low-latency AudioPool
/// (Android SoundPool), so rapid taps and the win cascade overlap instead
/// of cutting each other off. Music is a looping BGM that pauses with the
/// app lifecycle. Any audio failure is logged and swallowed: sound must
/// never crash or block the game.
class FlameAudioService implements AudioService {
  static const _music = 'music.ogg';
  static const landSteps = 7;
  static const crushTakes = 3;

  final Map<String, AudioPool> _pools = {};
  bool _sound = true;
  bool _musicOn = true;
  bool _musicWanted = false;
  bool _musicPlaying = false;

  @override
  Future<void> init() async {
    try {
      unawaited(FlameAudio.bgm.initialize());
      final files = <String>{
        for (final s in Sfx.values)
          if (s != Sfx.land && s != Sfx.crush) '${s.file}.ogg',
        for (var i = 1; i <= landSteps; i++) 'land_$i.ogg',
        for (var i = 1; i <= crushTakes; i++) 'crush_$i.ogg',
      };
      for (final f in files) {
        final busy = f.startsWith('crush') || f.startsWith('land');
        _pools[f] = await FlameAudio.createPool(f, minPlayers: 1, maxPlayers: busy ? 4 : 2);
      }
      await FlameAudio.audioCache.load(_music);
    } on Object catch (e) {
      AppLogger.warn('Audio init failed; continuing silently', e);
    }
  }

  String _file(Sfx sfx, int variant) => switch (sfx) {
    Sfx.land => 'land_${variant.clamp(0, landSteps - 1) + 1}.ogg',
    Sfx.crush => 'crush_${variant % crushTakes + 1}.ogg',
    _ => '${sfx.file}.ogg',
  };

  @override
  void play(Sfx sfx, {int variant = 0, double volume = 1}) {
    if (!_sound) return;
    final pool = _pools[_file(sfx, variant)];
    if (pool == null) return;
    pool.start(volume: volume).catchError((Object e) {
      AppLogger.warn('Sfx failed', e);
      return () async {};
    });
  }

  @override
  void startMusic() {
    _musicWanted = true;
    _syncMusic();
  }

  @override
  void stopMusic() {
    _musicWanted = false;
    _syncMusic();
  }

  void _syncMusic() {
    final should = _musicWanted && _musicOn;
    try {
      if (should && !_musicPlaying) {
        _musicPlaying = true;
        FlameAudio.bgm.play(_music, volume: 0.35);
      } else if (!should && _musicPlaying) {
        _musicPlaying = false;
        FlameAudio.bgm.stop();
      }
    } on Object catch (e) {
      AppLogger.warn('Music failed', e);
    }
  }

  @override
  set soundEnabled(bool value) => _sound = value;

  @override
  set musicEnabled(bool value) {
    _musicOn = value;
    _syncMusic();
  }

  @override
  void dispose() {
    for (final p in _pools.values) {
      p.dispose();
    }
    FlameAudio.bgm.dispose();
  }
}
