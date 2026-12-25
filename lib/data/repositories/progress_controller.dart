import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../domain/progression/daily_reward.dart';
import '../../domain/progression/gem_collection.dart';
import '../../domain/progression/shape_collection.dart';
import '../../domain/progression/star_rating.dart';
import '../../domain/puzzle/booster.dart';
import '../models/game_settings.dart';
import '../models/player_progress.dart';
import 'progress_repository.dart';

/// What a win paid out, for the Level Complete screen.
class WinReward {
  const WinReward({
    required this.coins,
    required this.firstWin,
    this.gemPiece,
    this.gemstoneCompleted,
    this.shape,
    this.gems = 0,
  });

  final int coins;
  final bool firstWin;

  /// Gemstone that received a piece (first wins only).
  final Gemstone? gemPiece;
  final Gemstone? gemstoneCompleted;

  /// Collection shape awarded (special levels, first win only).
  final String? shape;
  final int gems;
}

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

  /// Coins for completing a gemstone.
  static const gemstoneBonus = 250;

  final ProgressRepository _repository;
  PlayerProgress _progress;
  GameSettings _settings;

  PlayerProgress get progress => _progress;
  GameSettings get settings => _settings;
  GemCollection get gemCollection => GemCollection(_progress.gemPieces);

  /// Applies a win and returns what was awarded.
  Future<WinReward> recordWin({
    required int levelId,
    required int stars,
    required int levelCount,
    String? collectible,
  }) async {
    final previous = _progress.starsFor(levelId);
    final firstWin = previous == 0;
    var coins = coinReward(stars);
    var gems = 0;
    Gemstone? piece;
    Gemstone? completed;
    if (firstWin) {
      piece = gemCollection.active;
      final after = GemCollection(_progress.gemPieces + 1);
      if (piece != null && after.isUnlocked(piece)) {
        completed = piece;
        coins += gemstoneBonus;
      }
    }
    // A gem for every new 3-star clear.
    if (stars == 3 && previous < 3) gems = 1;
    final next = levelId + 1;
    _progress = _progress.copyWith(
      coins: _progress.coins + coins,
      gems: _progress.gems + gems,
      stars: {..._progress.stars, levelId: math.max(stars, previous)},
      highestUnlocked: next > _progress.highestUnlocked && next <= levelCount
          ? next
          : _progress.highestUnlocked,
      gemPieces: firstWin ? _progress.gemPieces + 1 : _progress.gemPieces,
      shapes: firstWin && collectible != null ? {..._progress.shapes, collectible} : null,
    );
    await _persist();
    return WinReward(
      coins: coins,
      firstWin: firstWin,
      gemPiece: piece,
      gemstoneCompleted: completed,
      shape: firstWin ? collectible : null,
      gems: gems,
    );
  }

  /// Spends one booster. Returns false when none are left.
  Future<bool> spendBooster(Booster booster) async {
    final count = _progress.boosterCount(booster);
    if (count <= 0) return false;
    _progress = _progress.copyWith(boosters: {..._progress.boosters, booster: count - 1});
    await _persist();
    return true;
  }

  Future<void> grantBoosters(Map<Booster, int> grant) async {
    final next = {..._progress.boosters};
    grant.forEach((b, n) => next[b] = (next[b] ?? 0) + n);
    _progress = _progress.copyWith(boosters: next);
    await _persist();
  }

  Future<void> grantBooster(Booster booster, [int amount = 1]) =>
      grantBoosters({booster: amount});

  Future<void> addCoins(int amount) async {
    _progress = _progress.copyWith(coins: _progress.coins + amount);
    await _persist();
  }

  Future<bool> spendCoins(int amount) async {
    if (_progress.coins < amount) return false;
    _progress = _progress.copyWith(coins: _progress.coins - amount);
    await _persist();
    return true;
  }

  Future<bool> spendGems(int amount) async {
    if (_progress.gems < amount) return false;
    _progress = _progress.copyWith(gems: _progress.gems - amount);
    await _persist();
    return true;
  }

  // ------------------------------------------------------------ daily

  int? dailyClaimable(DateTime now) => DailyCalendar.claimableIndex(
    lastClaimDay: _progress.lastDailyDay,
    streak: _progress.dailyStreak,
    today: DailyCalendar.dayNumber(now),
  );

  /// Claims today's reward ([multiplier] 2 after a rewarded ad).
  Future<DailyReward?> claimDaily(DateTime now, {int multiplier = 1}) async {
    final index = dailyClaimable(now);
    if (index == null) return null;
    final reward = DailyCalendar.days[index].times(multiplier);
    final boosters = {..._progress.boosters};
    reward.boosters.forEach((b, n) => boosters[b] = (boosters[b] ?? 0) + n);
    _progress = _progress.copyWith(
      coins: _progress.coins + reward.coins,
      gems: _progress.gems + reward.gems,
      boosters: boosters,
      dailyStreak: index + 1,
      lastDailyDay: DailyCalendar.dayNumber(now),
    );
    await _persist();
    return reward;
  }

  // ------------------------------------------------------------ chests

  bool chestReady(int chest) =>
      !_progress.claimedChests.contains(chest) &&
      _progress.highestUnlocked > MapChests.afterLevel(chest) &&
      _progress.totalStars >= MapChests.starsNeeded(chest);

  /// Opens a map chest: coins plus one booster (rotates by chest number).
  Future<Booster?> claimChest(int chest) async {
    if (!chestReady(chest)) return null;
    final booster = Booster.values[chest % Booster.values.length];
    _progress = _progress.copyWith(
      coins: _progress.coins + MapChests.coins,
      boosters: {..._progress.boosters, booster: _progress.boosterCount(booster) + 1},
      claimedChests: {..._progress.claimedChests, chest},
    );
    await _persist();
    return booster;
  }

  // ------------------------------------------------------------ videos

  /// Shop video rewards per day (industry norm: a handful, so videos stay
  /// a treat and never replace playing).
  static const adRewardsPerDay = 8;
  int get adRewardsPerDayLabel => adRewardsPerDay;

  int adRewardsLeft(DateTime now) => _progress.adRewardDay == DailyCalendar.dayNumber(now)
      ? (adRewardsPerDay - _progress.adRewardsUsed).clamp(0, adRewardsPerDay)
      : adRewardsPerDay;

  /// Counts one Shop video reward for today.
  Future<void> noteAdReward(DateTime now) async {
    final today = DailyCalendar.dayNumber(now);
    final used = _progress.adRewardDay == today ? _progress.adRewardsUsed : 0;
    _progress = _progress.copyWith(adRewardDay: today, adRewardsUsed: used + 1);
    await _persist();
  }

  Future<void> addGems(int amount) async {
    _progress = _progress.copyWith(gems: _progress.gems + amount);
    await _persist();
  }

  // ------------------------------------------------------------ misc

  Future<void> setNoAds() async {
    _progress = _progress.copyWith(noAds: true);
    await _persist();
  }

  Future<void> setTutorialDone(bool done) async {
    _progress = _progress.copyWith(tutorialDone: done);
    await _persist();
  }

  /// "Delete My Data": wipes progress and settings back to a fresh install.
  Future<void> reset() async {
    _progress = const PlayerProgress();
    _settings = const GameSettings();
    notifyListeners();
    await _repository.saveProgress(_progress);
    await _repository.saveSettings(_settings);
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
