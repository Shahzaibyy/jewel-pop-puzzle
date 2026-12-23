/// Global tunables. Gameplay balance values live in level JSON, not here.
abstract final class GameConstants {
  static const appName = 'Jewel Pop-In';
  static const tagline = 'Gem Sort Puzzle';

  /// Show an interstitial at most every N completed levels.
  static const interstitialEvery = 3;

  /// No interstitials before this level (first-session retention).
  static const interstitialFromLevel = 5;
}
