import '../../domain/puzzle/booster.dart';

/// Everything the player owns. Persisted as one versioned JSON blob.
class PlayerProgress {
  const PlayerProgress({
    this.coins = 0,
    this.highestUnlocked = 1,
    this.stars = const {},
    this.boosters = const {
      Booster.hint: 2,
      Booster.undo: 3,
      Booster.extraSlots: 1,
      Booster.hammer: 1,
    },
    this.gemPieces = 0,
  });

  static const schemaVersion = 1;

  final int coins;
  final int highestUnlocked;

  /// Best stars per level id.
  final Map<int, int> stars;
  final Map<Booster, int> boosters;
  final int gemPieces;

  int starsFor(int levelId) => stars[levelId] ?? 0;
  int boosterCount(Booster b) => boosters[b] ?? 0;
  int get totalStars => stars.values.fold(0, (a, b) => a + b);

  PlayerProgress copyWith({
    int? coins,
    int? highestUnlocked,
    Map<int, int>? stars,
    Map<Booster, int>? boosters,
    int? gemPieces,
  }) => PlayerProgress(
    coins: coins ?? this.coins,
    highestUnlocked: highestUnlocked ?? this.highestUnlocked,
    stars: stars ?? this.stars,
    boosters: boosters ?? this.boosters,
    gemPieces: gemPieces ?? this.gemPieces,
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'coins': coins,
    'highestUnlocked': highestUnlocked,
    'stars': stars.map((k, v) => MapEntry('$k', v)),
    'boosters': boosters.map((k, v) => MapEntry(k.name, v)),
    'gemPieces': gemPieces,
  };

  /// Throws [FormatException] on unknown schema; callers fall back to
  /// defaults rather than crash.
  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    final version = json['schemaVersion'] as int? ?? 0;
    if (version != schemaVersion) {
      throw FormatException('Unsupported progress schema $version');
    }
    final boosters = <Booster, int>{};
    final rawBoosters = json['boosters'] as Map<String, dynamic>? ?? const {};
    for (final b in Booster.values) {
      boosters[b] = rawBoosters[b.name] as int? ?? 0;
    }
    return PlayerProgress(
      coins: json['coins'] as int? ?? 0,
      highestUnlocked: json['highestUnlocked'] as int? ?? 1,
      stars: (json['stars'] as Map<String, dynamic>? ?? const {}).map(
        (k, v) => MapEntry(int.parse(k), v as int),
      ),
      boosters: boosters,
      gemPieces: json['gemPieces'] as int? ?? 0,
    );
  }
}
