import '../puzzle/booster.dart';

/// One day of the 7-day login calendar.
class DailyReward {
  const DailyReward({this.coins = 0, this.boosters = const {}, this.gems = 0});

  final int coins;
  final Map<Booster, int> boosters;
  final int gems;

  DailyReward times(int k) => DailyReward(
    coins: coins * k,
    boosters: boosters.map((b, n) => MapEntry(b, n * k)),
    gems: gems * k,
  );
}

/// 7-day streak calendar. Missing a day restarts at day 1; after day 7 the
/// cycle starts again. Days are counted as local calendar days since epoch,
/// so the rules stay pure and testable (the caller passes "today").
abstract final class DailyCalendar {
  static const days = <DailyReward>[
    DailyReward(coins: 50),
    DailyReward(boosters: {Booster.hint: 1}),
    DailyReward(coins: 100),
    DailyReward(coins: 100, boosters: {Booster.undo: 1}),
    DailyReward(coins: 150),
    DailyReward(boosters: {Booster.magnet: 1}),
    DailyReward(coins: 500, gems: 2, boosters: {Booster.hammer: 1, Booster.extraSlots: 1}),
  ];

  static int dayNumber(DateTime local) =>
      DateTime.utc(local.year, local.month, local.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// Index (0..6) of the reward claimable today, or null if already claimed.
  static int? claimableIndex({required int? lastClaimDay, required int streak, required int today}) {
    if (lastClaimDay == today) return null;
    if (lastClaimDay != null && today - lastClaimDay == 1) return streak % days.length;
    return 0;
  }

  /// Index to highlight as "today" (the claimed one if already claimed).
  static int currentIndex({required int? lastClaimDay, required int streak, required int today}) =>
      claimableIndex(lastClaimDay: lastClaimDay, streak: streak, today: today) ??
      (streak - 1) % days.length;
}
