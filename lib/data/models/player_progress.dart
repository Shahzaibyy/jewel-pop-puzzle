import '../../domain/puzzle/booster.dart';

/// Everything the player owns. Persisted as one versioned JSON blob.
class PlayerProgress {
  const PlayerProgress({
    this.coins = 200,
    this.gems = 3,
    this.highestUnlocked = 1,
    this.stars = const {},
    this.boosters = defaultBoosters,
    this.gemPieces = 0,
    this.shapes = const {},
    this.claimedChests = const {},
    this.dailyStreak = 0,
    this.lastDailyDay,
    this.noAds = false,
    this.tutorialDone = false,
    this.adRewardDay,
    this.adRewardsUsed = 0,
  });

  static const schemaVersion = 2;

  static const defaultBoosters = {
    Booster.hint: 2,
    Booster.undo: 1,
    Booster.extraSlots: 1,
    Booster.magnet: 0,
    Booster.hammer: 1,
  };

  final int coins;

  /// Premium currency for the Lucky wheel and Mystery chest.
  final int gems;
  final int highestUnlocked;

  /// Best stars per level id.
  final Map<int, int> stars;
  final Map<Booster, int> boosters;

  /// One per level won for the first time; fills the gemstones.
  final int gemPieces;

  /// Collected special-level shapes (ids from LevelCatalog.collectibles).
  final Set<String> shapes;

  /// Map chests already opened (chest numbers, 1-based).
  final Set<int> claimedChests;
  final int dailyStreak;
  final int? lastDailyDay;
  final bool noAds;
  final bool tutorialDone;

  /// Day number (DailyCalendar.dayNumber) of [adRewardsUsed].
  final int? adRewardDay;

  /// Shop video rewards claimed on [adRewardDay] (capped per day).
  final int adRewardsUsed;

  int starsFor(int levelId) => stars[levelId] ?? 0;
  int boosterCount(Booster b) => boosters[b] ?? 0;
  int get totalStars => stars.values.fold(0, (a, b) => a + b);

  PlayerProgress copyWith({
    int? coins,
    int? gems,
    int? highestUnlocked,
    Map<int, int>? stars,
    Map<Booster, int>? boosters,
    int? gemPieces,
    Set<String>? shapes,
    Set<int>? claimedChests,
    int? dailyStreak,
    int? lastDailyDay,
    bool? noAds,
    bool? tutorialDone,
    int? adRewardDay,
    int? adRewardsUsed,
  }) => PlayerProgress(
    coins: coins ?? this.coins,
    gems: gems ?? this.gems,
    highestUnlocked: highestUnlocked ?? this.highestUnlocked,
    stars: stars ?? this.stars,
    boosters: boosters ?? this.boosters,
    gemPieces: gemPieces ?? this.gemPieces,
    shapes: shapes ?? this.shapes,
    claimedChests: claimedChests ?? this.claimedChests,
    dailyStreak: dailyStreak ?? this.dailyStreak,
    lastDailyDay: lastDailyDay ?? this.lastDailyDay,
    noAds: noAds ?? this.noAds,
    tutorialDone: tutorialDone ?? this.tutorialDone,
    adRewardDay: adRewardDay ?? this.adRewardDay,
    adRewardsUsed: adRewardsUsed ?? this.adRewardsUsed,
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'coins': coins,
    'gems': gems,
    'highestUnlocked': highestUnlocked,
    'stars': stars.map((k, v) => MapEntry('$k', v)),
    'boosters': boosters.map((k, v) => MapEntry(k.name, v)),
    'gemPieces': gemPieces,
    'shapes': shapes.toList(),
    'claimedChests': claimedChests.toList(),
    'dailyStreak': dailyStreak,
    'lastDailyDay': lastDailyDay,
    'noAds': noAds,
    'tutorialDone': tutorialDone,
    'adRewardDay': adRewardDay,
    'adRewardsUsed': adRewardsUsed,
  };

  /// Reads schema 1 (migrates) and 2. Throws [FormatException] on anything
  /// else; callers fall back to defaults rather than crash.
  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    final version = json['schemaVersion'] as int? ?? 0;
    if (version < 1 || version > schemaVersion) {
      throw FormatException('Unsupported progress schema $version');
    }
    final boosters = <Booster, int>{};
    final rawBoosters = json['boosters'] as Map<String, dynamic>? ?? const {};
    for (final b in Booster.values) {
      boosters[b] = rawBoosters[b.name] as int? ?? 0;
    }
    return PlayerProgress(
      coins: json['coins'] as int? ?? 0,
      // v1 had no gems: start migrated players with the default.
      gems: json['gems'] as int? ?? 3,
      highestUnlocked: json['highestUnlocked'] as int? ?? 1,
      stars: (json['stars'] as Map<String, dynamic>? ?? const {}).map(
        (k, v) => MapEntry(int.parse(k), v as int),
      ),
      boosters: boosters,
      gemPieces: json['gemPieces'] as int? ?? 0,
      shapes: {...(json['shapes'] as List<dynamic>? ?? const []).cast<String>()},
      claimedChests: {...(json['claimedChests'] as List<dynamic>? ?? const []).cast<int>()},
      dailyStreak: json['dailyStreak'] as int? ?? 0,
      lastDailyDay: json['lastDailyDay'] as int?,
      noAds: json['noAds'] as bool? ?? false,
      tutorialDone: json['tutorialDone'] as bool? ?? version < 2,
      adRewardDay: json['adRewardDay'] as int?,
      adRewardsUsed: json['adRewardsUsed'] as int? ?? 0,
    );
  }
}
