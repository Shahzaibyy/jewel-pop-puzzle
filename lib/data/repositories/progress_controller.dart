import 'package:flutter/foundation.dart';

import '../../domain/progression/star_rating.dart';
import '../../domain/puzzle/booster.dart';
import '../models/game_settings.dart';
import '../models/player_progress.dart';
import 'progress_repository.dart';

/// App-wide observable progress + settings. UI listens; every change is
/// persisted immediately (small blob, so this is cheap).
class ProgressController extends ChangeNotifier {
  ProgressController(this._repository, this._progress, this._settings);

  static Future<ProgressController> load(ProgressRepository repository) async =>
      ProgressController(
        repository,
        await repository.loadProgress(),
        await repository.loadSettings(),
      );

  final ProgressRepository _repository;
  PlayerProgress _progress;
  GameSettings _settings;

  PlayerProgress get progress => _progress;
  GameSettings get settings => _settings;

  /// Applies a win and returns the coins awarded.
  Future<int> recordWin({
    required int levelId,
    required int stars,
    required int levelCount,
  }) async {
    final firstWin = _progress.starsFor(levelId) == 0;
    final coins = coinReward(stars);
    final best = stars > _progress.starsFor(levelId)
        ? stars
        : _progress.starsFor(levelId);
    final next = levelId + 1;
    _progress = _progress.copyWith(
      coins: _progress.coins + coins,
      stars: {..._progress.stars, levelId: best},
      highestUnlocked: next > _progress.highestUnlocked && next <= levelCount
          ? next
          : _progress.highestUnlocked,
      gemPieces: firstWin ? _progress.gemPieces + 1 : _progress.gemPieces,
    );
    await _persist();
    return coins;
  }

  /// Spends one booster. Returns false when none are left.
  Future<bool> spendBooster(Booster booster) async {
    final count = _progress.boosterCount(booster);
    if (count <= 0) return false;
    _progress = _progress.copyWith(
      boosters: {..._progress.boosters, booster: count - 1},
    );
    await _persist();
    return true;
  }

  /// Grants boosters, e.g. from a rewarded ad or a coin purchase.
  Future<void> grantBooster(Booster booster, [int amount = 1]) async {
    _progress = _progress.copyWith(
      boosters: {
        ..._progress.boosters,
        booster: _progress.boosterCount(booster) + amount,
      },
    );
    await _persist();
  }

  Future<void> updateSettings(GameSettings settings) async {
    _settings = settings;
    notifyListeners();
    await _repository.saveSettings(settings);
  }

  Future<void> _persist() async {
    notifyListeners();
    await _repository.saveProgress(_progress);
  }
}
