import '../puzzle/gem.dart';
import '../puzzle/puzzle_rules.dart';
import '../puzzle/puzzle_state.dart';
import 'level_def.dart';

/// Greedy solver: always take a gem whose color is closest to popping,
/// preferring colors with enough free gems to finish the set.
///
/// A win is a constructive proof the level is solvable without boosters.
/// (A loss does not prove the opposite, so CI treats it as a design error.)
class LevelSolver {
  const LevelSolver();

  /// Returns the winning gem order, or null if greedy play loses.
  List<int>? solve(LevelDef level) {
    final rules = PuzzleRules(level);
    var state = rules.initialState();
    final order = <int>[];
    while (rules.status(state) == PuzzleStatus.playing) {
      final gem = _pick(rules, state);
      order.add(gem.id);
      state = rules.tap(state, gem.id).state;
    }
    return rules.status(state) == PuzzleStatus.won ? order : null;
  }

  Gem _pick(PuzzleRules rules, PuzzleState state) {
    final free = rules.freeGems(state);
    Gem? best;
    var bestScore = -1;
    for (final g in free) {
      final inTray = state.trayCount(g.color);
      final freeOfColor = free.where((f) => f.color == g.color).length;
      final completes = inTray + freeOfColor >= rules.level.matchSize ? 1 : 0;
      final score = completes * 100 + inTray * 10 + freeOfColor;
      if (score > bestScore) {
        best = g;
        bestScore = score;
      }
    }
    return best!;
  }
}
