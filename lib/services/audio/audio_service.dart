/// Sound effects used by the game. Keys map to files in assets/audio/.
enum Sfx { tap, collect, pop, stoneBreak, win, lose, button }

/// Audio abstraction. Implement with flame_audio (pooled SFX + looping BGM)
/// once real assets exist; the game only depends on this interface.
abstract interface class AudioService {
  Future<void> init();
  void play(Sfx sfx);
  void startMusic();
  void stopMusic();
  set soundEnabled(bool value);
  set musicEnabled(bool value);
  void dispose();
}

/// No-op implementation for tests and for builds without audio assets.
class SilentAudioService implements AudioService {
  @override
  Future<void> init() async {}

  @override
  void play(Sfx sfx) {}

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
