import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_service.dart';

/// Ad unit ids.
///
/// Every build shows Google's public test ads unless it is a release build
/// made with `--dart-define=ADS_LIVE=true` AND the real unit ids below are
/// filled in (create the Jewelwise app and its units in AdMob first).
/// Testing never taps a live ad (AdMob treats that as invalid traffic).
/// A `--dart-define=ADMOB_BANNER=...` (or _INTERSTITIAL / _REWARDED) still
/// overrides either.
///
/// The AdMob *app* id lives in android/gradle.properties (`admobAppId`).
abstract final class AdUnits {
  static const _rewarded = String.fromEnvironment('ADMOB_REWARDED');
  static const _interstitial = String.fromEnvironment('ADMOB_INTERSTITIAL');
  static const _banner = String.fromEnvironment('ADMOB_BANNER');

  /// Jewelwise on AdMob (publisher pub-4247365943227107). Empty until the
  /// app and its ad units are created in AdMob; while empty, test ads show.
  static const realBanner = '';
  static const realInterstitial = '';
  static const realRewarded = '';

  /// Real units only when built with `--dart-define=ADS_LIVE=true`.
  /// Without it every build, release included, shows Google test ads, so
  /// closed-testing builds can't generate invalid traffic.
  static const _live = bool.fromEnvironment('ADS_LIVE');

  static bool get _ios => !kIsWeb && Platform.isIOS;

  static String _pick(
    String define,
    String real,
    String testAndroid,
    String testIos,
  ) {
    if (define.isNotEmpty) return define;
    if (_live && kReleaseMode && real.isNotEmpty && !_ios) return real;
    return _ios ? testIos : testAndroid;
  }

  static String get rewarded => _pick(
    _rewarded,
    realRewarded,
    'ca-app-pub-3940256099942544/5224354917',
    'ca-app-pub-3940256099942544/1712485313',
  );

  static String get interstitial => _pick(
    _interstitial,
    realInterstitial,
    'ca-app-pub-3940256099942544/1033173712',
    'ca-app-pub-3940256099942544/4411468910',
  );

  static String get banner => _pick(
    _banner,
    realBanner,
    'ca-app-pub-3940256099942544/9214589741',
    'ca-app-pub-3940256099942544/2934735716',
  );

  static bool get usingTestIds => [
    rewarded,
    interstitial,
    banner,
  ].any((id) => id.startsWith('ca-app-pub-3940256099942544'));
}

enum _Reward { earned, skipped, unavailable }

/// AdMob implementation with pre-loading and simple frequency capping.
class AdMobAdService implements AdService {
  AdMobAdService({
    this.minInterstitialGap = const Duration(seconds: 90),
    this.onFullScreen,
  });

  /// Called with true when a full-screen ad opens and false when it closes,
  /// so the game can pause its music under the ad.
  final void Function(bool showing)? onFullScreen;

  /// A loaded ad is only valid for an hour; older ones are thrown away and
  /// reloaded instead of failing to show.
  static const _maxAdAge = Duration(minutes: 55);

  /// Never two interstitials within this gap (the level-count rules live
  /// in [InterstitialPolicy]).
  final Duration minInterstitialGap;

  bool _started = false;
  bool _canRequest = false;
  Completer<void>? _init;
  RewardedAd? _rewarded;
  InterstitialAd? _interstitial;
  bool _loadingRewarded = false;
  bool _loadingInterstitial = false;
  int _rewardedRetry = 0;
  DateTime? _lastInterstitial;
  DateTime? _rewardedLoadedAt;
  DateTime? _interstitialLoadedAt;

  /// Last time any full-screen ad closed: no interstitial right after the
  /// player chose to watch a rewarded one.
  DateTime? _lastFullScreen;
  int _interstitialRetry = 0;

  static bool _stale(DateTime? loadedAt) =>
      loadedAt == null || DateTime.now().difference(loadedAt) > _maxAdAge;

  @override
  bool get rewardedReady => _rewarded != null;

  @override
  bool get bannersAllowed => _started && _canRequest;

  @override
  Future<void> init() {
    final existing = _init;
    if (existing != null) return existing.future;
    final c = _init = Completer<void>();
    unawaited(_doInit().whenComplete(c.complete));
    return c.future;
  }

  Future<void> _doInit() async {
    try {
      await _gatherConsent();
      _canRequest = await ConsentInformation.instance.canRequestAds();
      if (!_canRequest) return;
      await MobileAds.instance.initialize();
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          // Puzzle game for everyone: keep ads family-friendly.
          maxAdContentRating: MaxAdContentRating.pg,
        ),
      );
      _started = true;
      _loadRewarded();
      _loadInterstitial();
    } on Object catch (e) {
      debugPrint('Ads disabled: $e');
    }
  }

  Future<void> _gatherConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        if (!done.isCompleted) done.complete();
      },
      (_) {
        // Offline or misconfigured: fall back to whatever was stored.
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future.timeout(const Duration(seconds: 8), onTimeout: () {});
  }

  void _loadRewarded() {
    if (!_started || _loadingRewarded || _rewarded != null) return;
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: AdUnits.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingRewarded = false;
          _rewardedRetry = 0;
          _rewarded = ad;
          _rewardedLoadedAt = DateTime.now();
        },
        onAdFailedToLoad: (e) {
          _loadingRewarded = false;
          // Exponential back-off: 2s, 4s, 8s ... capped at 64s.
          final wait = Duration(seconds: 1 << (++_rewardedRetry).clamp(1, 6));
          Timer(wait, _loadRewarded);
        },
      ),
    );
  }

  void _loadInterstitial() {
    if (!_started || _loadingInterstitial || _interstitial != null) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: AdUnits.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitialRetry = 0;
          _interstitial = ad;
          _interstitialLoadedAt = DateTime.now();
        },
        onAdFailedToLoad: (_) {
          _loadingInterstitial = false;
          // Same back-off as rewarded: 2s, 4s ... 64s.
          final wait = Duration(
            seconds: 1 << (++_interstitialRetry).clamp(1, 6),
          );
          Timer(wait, _loadInterstitial);
        },
      ),
    );
  }

  @override
  Future<bool> privacyOptionsRequired() async {
    try {
      await init();
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> showPrivacyOptions() async {
    final done = Completer<void>();
    try {
      await ConsentForm.showPrivacyOptionsForm((_) {
        if (!done.isCompleted) done.complete();
      });
    } on Object catch (e) {
      debugPrint('Privacy options failed: $e');
      if (!done.isCompleted) done.complete();
    }
    await done.future;
    _canRequest = await ConsentInformation.instance.canRequestAds();
    if (_canRequest && !_started) {
      _init = null;
      await init();
    }
  }

  @override
  Future<bool> showRewarded() async => await _showRewarded() == _Reward.earned;

  Future<_Reward> _showRewarded() async {
    if (_rewarded != null && _stale(_rewardedLoadedAt)) {
      unawaited(_rewarded!.dispose());
      _rewarded = null;
    }
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      return _Reward.unavailable;
    }
    _rewarded = null;
    final result = Completer<_Reward>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => onFullScreen?.call(true),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadRewarded();
        _closed();
        if (!result.isCompleted) {
          result.complete(
            earned ? _Reward.earned : _Reward.skipped,
          );
        }
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadRewarded();
        _closed();
        if (!result.isCompleted) result.complete(_Reward.unavailable);
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return result.future;
  }

  void _closed() {
    _lastFullScreen = DateTime.now();
    onFullScreen?.call(false);
  }

  /// Called only at a natural break, when [InterstitialPolicy] allows it.
  /// Never within [minInterstitialGap] of the last one, and never within a
  /// minute of any full-screen ad (e.g. a rewarded video just watched).
  @override
  Future<void> showInterstitial() async {
    if (_interstitial != null && _stale(_interstitialLoadedAt)) {
      unawaited(_interstitial!.dispose());
      _interstitial = null;
    }
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    final last = _lastInterstitial;
    if (last != null && DateTime.now().difference(last) < minInterstitialGap) {
      return;
    }
    final anyAd = _lastFullScreen;
    if (anyAd != null &&
        DateTime.now().difference(anyAd) < const Duration(seconds: 60)) {
      return;
    }
    _interstitial = null;
    _lastInterstitial = DateTime.now();
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => onFullScreen?.call(true),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitial();
        _closed();
        if (!closed.isCompleted) closed.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadInterstitial();
        _closed();
        if (!closed.isCompleted) closed.complete();
      },
    );
    await ad.show();
    return closed.future;
  }
}

