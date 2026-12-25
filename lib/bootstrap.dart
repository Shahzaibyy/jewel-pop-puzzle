import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/app_services.dart';
import 'core/logging/app_logger.dart';
import 'data/repositories/level_repository.dart';
import 'data/repositories/progress_controller.dart';
import 'data/repositories/progress_repository.dart';
import 'data/storage/key_value_store.dart';
import 'data/storage/shared_prefs_store.dart';
import 'services/ads/admob_ad_service.dart';
import 'services/analytics/analytics_service.dart';
import 'services/audio/audio_service.dart';
import 'services/voice/voice_service.dart';
import 'services/haptics/haptics_service.dart';

/// Builds every dependency, installs global error handlers, then runs the app.
Future<void> bootstrap(Widget Function(AppServices services) builder) async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    AppLogger.error('Flutter error', details.exception, details.stack);
  };
  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    AppLogger.error('Uncaught error', error, stack);
    return true;
  };

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final store = await _openStore();

  // Music and voice pause under full-screen ads (AdMob policy: the ad's
  // own audio must not fight the game's).
  late final AppServices services;
  services = AppServices(
    progress: await ProgressController.load(ProgressRepository(store)),
    levels: LevelRepository(),
    audio: FlameAudioService(),
    haptics: SystemHapticsService(),
    ads: AdMobAdService(
      onFullScreen: (showing) {
        if (showing) {
          services.voice.stop();
          services.audio.stopMusic();
        } else {
          services.audio.startMusic();
        }
      },
    ),
    analytics: DebugAnalyticsService(),
    voice: AssetVoiceService(),
  );
  await services.audio.init();
  await services.voice.init();
  services.applySettings();
  services.audio.startMusic();
  // Ads load in the background; gameplay never waits for them.
  unawaited(services.ads.init());

  runApp(builder(services));
}

Future<KeyValueStore> _openStore() async {
  try {
    return await SharedPrefsStore.create();
  } on Object catch (e) {
    // Never block startup on storage: play without persistence instead.
    AppLogger.warn('Storage unavailable, progress will not be saved', e);
    return InMemoryKeyValueStore();
  }
}
