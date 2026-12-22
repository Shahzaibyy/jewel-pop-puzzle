/// Stars for a won level. Pure and deterministic.
///
/// 3 stars: within par and no boosters.
/// 2 stars: within 125% of par, or within par with boosters.
/// 1 star: any win.
int starRating({
  required int moves,
  required int par,
  required int boostersUsed,
}) {
  if (moves <= par && boostersUsed == 0) return 3;
  if (moves <= par || moves * 4 <= par * 5) return 2;
  return 1;
}

/// Coins awarded for a win.
int coinReward(int stars) => 10 + stars * 10;
