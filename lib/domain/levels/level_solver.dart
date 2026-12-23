import '../puzzle/puzzle_rules.dart';
import '../puzzle/puzzle_state.dart';

/// Greedy solver that follows the Euler-circuit strategy:
///
/// 1. send a tray gem home when its region has a hole;
/// 2. else move a misplaced gem straight into a hole of its home region,
///    preferring the one whose departure opens a hole another gem needs
///    (keeps the chain going);
/// 3. else lift one misplaced gem into the tray, from the region that the
///    most gems are waiting to enter (starts the longest chain).
///
/// On a stone-free board this is optimal (moves == [PuzzleRules.eulerPar]).
/// It powers Hint and Magnet and proves every generated level is winnable.
class LevelSolver {
  const LevelSolver(this.rules);

  final PuzzleRules rules;

  Move? nextMove(PuzzleState s) {
    if (rules.status(s) != PuzzleStatus.playing) return null;

    for (var i = 0; i < s.tray.length; i++) {
      final m = TrayMove(i);
      if (rules.canMove(s, m)) return m;
    }

    final demand = _demand(s);
    // Regions a tray gem is waiting for. Moving the hole into one of them
    // closes the current chain; do that last (Fleury: don't burn the
    // bridge while other edges remain), or the chain needs a second tray
    // trip and costs an extra move.
    final closing = {for (final g in s.tray) rules.gemColor[g]};
    BoardMove? bestDirect;
    var bestDirectScore = -1 << 30;
    BoardMove? bestLift;
    var bestLiftScore = -1;
    for (var slot = 0; slot < s.slots.length; slot++) {
      if (!rules.isMisplaced(s, slot)) continue;
      final here = rules.slotRegion[slot];
      if (s.isStoneIntact(here)) continue;
      final home = rules.gemColor[s.slots[slot]];
      final score = demand[here];
      if (rules.openHoles(s, home).isNotEmpty) {
        final directScore = closing.contains(here) ? score - 1000 : score;
        if (directScore > bestDirectScore) {
          bestDirectScore = directScore;
          bestDirect = BoardMove(slot);
        }
      } else if (!s.trayFull && score > bestLiftScore) {
        bestLiftScore = score;
        bestLift = BoardMove(slot);
      }
    }
    return bestDirect ?? bestLift;
  }

  /// Plays to the end. Returns the move count and the largest tray the win
  /// needed, or null on a loss (or when [maxMoves] is exceeded).
  ({int moves, int peakTray})? solve({int maxMoves = 2000}) {
    var s = rules.initialState();
    var peak = 0;
    while (s.moves < maxMoves) {
      switch (rules.status(s)) {
        case PuzzleStatus.won:
          return (moves: s.moves, peakTray: peak);
        case PuzzleStatus.lost:
          return null;
        case PuzzleStatus.playing:
      }
      final m = nextMove(s);
      if (m == null) return null;
      s = rules.apply(s, m).state;
      if (s.tray.length > peak) peak = s.tray.length;
    }
    return null;
  }

  /// Misplaced gems (board + tray) that want to enter each region.
  List<int> _demand(PuzzleState s) {
    final d = List.filled(rules.level.geometry.regionCount, 0);
    for (var slot = 0; slot < s.slots.length; slot++) {
      if (rules.isMisplaced(s, slot)) d[rules.gemColor[s.slots[slot]]]++;
    }
    for (final g in s.tray) {
      d[rules.gemColor[g]]++;
    }
    return d;
  }
}
