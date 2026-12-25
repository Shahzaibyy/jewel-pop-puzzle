import '../../core/constants/game_constants.dart';

/// Ads abstraction. The AdMob implementation (google_mobile_ads + UMP
/// consent) lives in admob_ad_service.dart; gameplay never imports the ads
/// SDK directly.
///
/// Rules every implementation must keep (Google Play / AdMob policy and
/// industry practice for puzzle games):
/// - never block gameplay; every call completes even offline;
/// - rewarded ads are always the player's choice, with the reward named
///   on the button before the ad plays;
/// - interstitials only at a natural break (between levels), capped;
/// - no ads during play; banners only on menu screens.
abstract interface class AdService {
  Future<void> init();

  /// Shows an interstitial if one is loaded. Completes when dismissed or
  /// immediately when none is available.
  Future<void> showInterstitial();

  /// Returns true only if the user earned the reward.
  Future<bool> showRewarded();

  bool get rewardedReady;

  /// Whether banner ads may be requested (SDK started, consent allows).
  bool get bannersAllowed;

  /// True where the law requires an in-app way to change ad consent
  /// (EEA, UK, Switzerland): Settings then shows "Ad privacy choices".
  Future<bool> privacyOptionsRequired();

  /// Opens Google's consent form so the player can change their choice.
  Future<void> showPrivacyOptions();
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

  @override
  bool get bannersAllowed => false;

  @override
  Future<bool> privacyOptionsRequired() async => false;

  @override
  Future<void> showPrivacyOptions() async {}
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
