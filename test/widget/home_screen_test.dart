import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/app/app_scope.dart';
import 'package:jewel_pop/app/app_services.dart';
import 'package:jewel_pop/data/repositories/level_repository.dart';
import 'package:jewel_pop/data/repositories/progress_controller.dart';
import 'package:jewel_pop/data/repositories/progress_repository.dart';
import 'package:jewel_pop/data/storage/key_value_store.dart';
import 'package:jewel_pop/features/home/home_screen.dart';
import 'package:jewel_pop/services/ads/ad_service.dart';
import 'package:jewel_pop/services/analytics/analytics_service.dart';
import 'package:jewel_pop/services/audio/audio_service.dart';
import 'package:jewel_pop/services/haptics/haptics_service.dart';
import 'package:jewel_pop/services/store/store_service.dart';
import 'package:material_ui/material_ui.dart';

/// Example of testing a screen with fake services: no plugins, no network.
void main() {
  testWidgets('home shows the next playable level and coins', (tester) async {
    final progress = await ProgressController.load(
      ProgressRepository(InMemoryKeyValueStore()),
    );
    await progress.recordWin(levelId: 1, stars: 3, levelCount: 3);

    final services = AppServices(
      progress: progress,
      levels: LevelRepository(),
      audio: SilentAudioService(),
      haptics: SystemHapticsService(),
      ads: NoAdsService(),
      analytics: DebugAnalyticsService(),
      store: DebugStoreService(),
    );

    await tester.pumpWidget(
      AppScope(
        services: services,
        child: MaterialApp(home: Scaffold(body: HomeScreen(onSelectTab: (_) {}))),
      ),
    );

    expect(find.text('PLAY • LEVEL 2'), findsOneWidget);
    expect(find.text('230'), findsOneWidget);
  });
}
