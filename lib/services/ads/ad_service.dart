import '../../core/constants/game_constants.dart';

/// Ads abstraction. The AdMob implementation (google_mobile_ads + UMP
/// consent) plugs in here; gameplay never imports the ads SDK directly.
///
/// Rules every implementation must keep:
/// - never block gameplay; every call completes even offline;
/// - rewarded ads are optional: callers always offer a coin alternative.
abstract interface class AdService {
  Future<void> init();

  /// Shows an interstitial if one is loaded. Completes when dismissed or
  /// immediately when none is available.
  Future<void> showInterstitial();

  /// Returns true only if the user earned the reward.
  Future<bool> showRewarded();

  bool get rewardedReady;
}

/// Default when ads are disabled, offline, or in tests.
class NoAdsService implements AdService {
  @override
  Future<void> init() async {}

  @override
  Future<void> showInterstitial() async {}

  @override
  Future<bool> showRewarded() async => false;

  @override
  bool get rewardedReady => false;
}

/// Pure frequency-capping policy, kept separate so it is unit-testable.
class InterstitialPolicy {
  InterstitialPolicy({
    this.every = GameConstants.interstitialEvery,
    this.fromLevel = GameConstants.interstitialFromLevel,
  });

  final int every;
  final int fromLevel;
  int _completedSinceLast = 0;

  /// Call after each completed level.
  bool shouldShowAfter(int levelId) {
    if (levelId < fromLevel) return false;
    _completedSinceLast++;
    if (_completedSinceLast < every) return false;
    _completedSinceLast = 0;
    return true;
  }
}
