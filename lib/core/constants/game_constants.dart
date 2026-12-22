/// Global tunables. Gameplay balance values live in level JSON, not here.
abstract final class GameConstants {
  static const appName = 'Jewel Pop Puzzle';

  /// Number of bundled level files in assets/levels/.
  static const levelCount = 3;

  /// Logical game resolution. The camera scales it to any screen.
  static const worldWidth = 720.0;
  static const worldHeight = 1280.0;

  /// Show an interstitial at most every N completed levels.
  static const interstitialEvery = 3;

  /// No interstitials before this level (first-session retention).
  static const interstitialFromLevel = 5;
}
