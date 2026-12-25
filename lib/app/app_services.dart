import '../data/repositories/level_repository.dart';
import '../data/repositories/progress_controller.dart';
import '../services/ads/ad_service.dart';
import '../services/analytics/analytics_service.dart';
import '../services/audio/audio_service.dart';
import '../services/haptics/haptics_service.dart';
import '../services/voice/voice_service.dart';

/// Composition root: every long-lived dependency, built once in
/// bootstrap and handed down through AppScope. Tests build their own.
class AppServices {
  AppServices({
    required this.progress,
    required this.levels,
    required this.audio,
    required this.haptics,
    required this.ads,
    required this.analytics,
    VoiceService? voice,
  }) : voice = voice ?? NoopVoiceService();

  final ProgressController progress;
  final LevelRepository levels;
  final AudioService audio;
  final HapticsService haptics;
  final AdService ads;
  final AnalyticsService analytics;
  final VoiceService voice;
  final InterstitialPolicy interstitialPolicy = InterstitialPolicy();

  /// Keeps audio/haptics in sync with saved settings.
  void applySettings() {
    final s = progress.settings;
    audio
      ..soundEnabled = s.sound
      ..musicEnabled = s.music;
    haptics.enabled = s.haptics;
    voice.enabled = s.voice;
  }

  /// Plays a rewarded ad when one is ready. Never required to progress.
  Future<bool> rewarded() async => ads.rewardedReady && await ads.showRewarded();
}
