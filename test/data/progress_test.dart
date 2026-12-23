import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/data/models/game_settings.dart';
import 'package:jewel_pop/data/models/player_progress.dart';
import 'package:jewel_pop/data/repositories/progress_controller.dart';
import 'package:jewel_pop/data/repositories/progress_repository.dart';
import 'package:jewel_pop/data/storage/key_value_store.dart';
import 'package:jewel_pop/domain/puzzle/booster.dart';

void main() {
  test('progress survives a save/load round trip', () async {
    final repo = ProgressRepository(InMemoryKeyValueStore());
    const original = PlayerProgress(
      coins: 120,
      highestUnlocked: 4,
      stars: {1: 3, 2: 2},
      boosters: {Booster.hint: 5, Booster.undo: 0, Booster.extraSlots: 1, Booster.magnet: 0, Booster.hammer: 2},
      gemPieces: 3,
    );
    await repo.saveProgress(original);
    final loaded = await repo.loadProgress();
    expect(loaded.toJson(), original.toJson());
  });

  test('corrupt data falls back to defaults', () async {
    final repo = ProgressRepository(
      InMemoryKeyValueStore({
        ProgressRepository.progressKey: '{not json',
        ProgressRepository.settingsKey: '[]',
      }),
    );
    expect((await repo.loadProgress()).coins, const PlayerProgress().coins);
    expect((await repo.loadSettings()).sound, isTrue);
  });

  test('unknown schema version falls back to defaults', () async {
    final repo = ProgressRepository(
      InMemoryKeyValueStore({ProgressRepository.progressKey: '{"schemaVersion": 99}'}),
    );
    expect((await repo.loadProgress()).highestUnlocked, 1);
  });

  test('recordWin awards coins, keeps best stars, unlocks next', () async {
    final store = InMemoryKeyValueStore();
    final controller = await ProgressController.load(ProgressRepository(store));
    await controller.recordWin(levelId: 1, stars: 2, levelCount: 3);
    await controller.recordWin(levelId: 1, stars: 1, levelCount: 3);
    final p = controller.progress;
    expect(p.starsFor(1), 2);
    expect(p.highestUnlocked, 2);
    expect(p.gemPieces, 1);
    expect(p.coins, const PlayerProgress().coins + 20 + 10);

    final reloaded = await ProgressController.load(ProgressRepository(store));
    expect(reloaded.progress.coins, const PlayerProgress().coins + 30);
  });

  test('last level does not unlock past the level count', () async {
    final controller = await ProgressController.load(
      ProgressRepository(InMemoryKeyValueStore()),
    );
    await controller.recordWin(levelId: 3, stars: 3, levelCount: 3);
    expect(controller.progress.highestUnlocked, 1);
  });

  test('spendBooster fails at zero', () async {
    final controller = await ProgressController.load(
      ProgressRepository(InMemoryKeyValueStore()),
    );
    final start = controller.progress.boosterCount(Booster.hammer);
    for (var i = 0; i < start; i++) {
      expect(await controller.spendBooster(Booster.hammer), isTrue);
    }
    expect(await controller.spendBooster(Booster.hammer), isFalse);
  });

  test('settings persist', () async {
    final store = InMemoryKeyValueStore();
    final controller = await ProgressController.load(ProgressRepository(store));
    await controller.updateSettings(const GameSettings(sound: false));
    final reloaded = await ProgressController.load(ProgressRepository(store));
    expect(reloaded.settings.sound, isFalse);
  });
}
