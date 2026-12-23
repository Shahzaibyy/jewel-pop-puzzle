import '../puzzle/booster.dart';

/// Lucky Boosts wheel and Mystery chest prizes. Slices are listed clockwise
/// from the top, matching the wheel art.
abstract final class LuckyWheel {
  static const gemCost = 1;

  static const slices = <Map<Booster, int>>[
    {Booster.hammer: 1},
    {Booster.hint: 2},
    {Booster.extraSlots: 1},
    {Booster.undo: 2},
    {Booster.magnet: 1},
    {Booster.hint: 1, Booster.undo: 1, Booster.extraSlots: 1}, // Booster Pack
  ];

  /// Mystery chest: one random booster.
  static const chestPrizes = [
    Booster.hammer,
    Booster.hint,
    Booster.undo,
    Booster.extraSlots,
    Booster.magnet,
  ];

  /// Rotation (in turns, clockwise) that stops slice [index] under the
  /// pointer at the top after [fullTurns] spins.
  static double stopTurns(int index, {int fullTurns = 5}) =>
      fullTurns + (slices.length - index) / slices.length;
}
