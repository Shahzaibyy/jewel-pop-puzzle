import '../levels/level_def.dart';
import 'gem.dart';
import 'gem_color.dart';
import 'puzzle_event.dart';
import 'puzzle_state.dart';

class MoveResult {
  const MoveResult(this.state, this.events);
  final PuzzleState state;
  final List<PuzzleEvent> events;
}

/// Pure rules. No Flutter, no Flame, no I/O — fully unit-testable.
///
/// 1. Tap a free gem (not under an intact stone) to move it into the tray.
/// 2. It is inserted next to gems of the same color.
/// 3. When [LevelDef.matchSize] of one color are in the tray, they pop.
/// 4. Won when board and tray are empty. Lost when the tray is full.
/// 5. When no free gem is left, the next stone breaks by itself. The hammer
///    breaks one early, which opens more options.
class PuzzleRules {
  const PuzzleRules(this.level);

  final LevelDef level;

  PuzzleState initialState() => PuzzleState(
    board: level.gems,
    tray: const [],
    trayCapacity: level.trayCapacity,
    intactStones: {for (final s in level.stones) s.id},
    moves: 0,
  );

  List<Gem> freeGems(PuzzleState state) =>
      state.board.where((g) => !state.isLocked(g)).toList();

  PuzzleStatus status(PuzzleState state) {
    if (state.board.isEmpty && state.tray.isEmpty) return PuzzleStatus.won;
    if (state.tray.length >= state.trayCapacity) return PuzzleStatus.lost;
    return PuzzleStatus.playing;
  }

  bool canTap(PuzzleState state, int gemId) {
    if (status(state) != PuzzleStatus.playing) return false;
    final gem = state.gemById(gemId);
    return gem != null && !state.isLocked(gem);
  }

  MoveResult tap(PuzzleState state, int gemId) {
    if (!canTap(state, gemId)) {
      throw StateError('Gem $gemId cannot be tapped');
    }
    final gem = state.gemById(gemId)!;
    final board = state.board.where((g) => g.id != gemId).toList();
    final tray = List<GemColor>.of(state.tray);

    final slot = tray.lastIndexOf(gem.color) + 1;
    final insertAt = slot == 0 ? tray.length : slot;
    tray.insert(insertAt, gem.color);
    final events = <PuzzleEvent>[GemCollected(gemId, insertAt)];

    if (tray.where((c) => c == gem.color).length >= level.matchSize) {
      var toRemove = level.matchSize;
      tray.removeWhere((c) {
        if (c == gem.color && toRemove > 0) {
          toRemove--;
          return true;
        }
        return false;
      });
      events.add(GemsMatched(gem.color, level.matchSize));
    }

    var next = state.copyWith(board: board, tray: tray, moves: state.moves + 1);
    // Auto-break: never leave the player with only locked gems.
    while (next.board.isNotEmpty && freeGems(next).isEmpty) {
      final stoneId = level.stones
          .map((s) => s.id)
          .firstWhere(next.intactStones.contains);
      final broken = breakStone(next, stoneId);
      next = broken.state;
      events.addAll(broken.events);
    }
    return MoveResult(next, events);
  }

  MoveResult breakStone(PuzzleState state, String stoneId) {
    if (!state.intactStones.contains(stoneId)) {
      throw StateError('Stone $stoneId is not intact');
    }
    final stones = Set<String>.of(state.intactStones)..remove(stoneId);
    return MoveResult(state.copyWith(intactStones: stones), [
      StoneBroken(stoneId),
    ]);
  }

  /// Simple hint: the free gem whose color is closest to a match.
  int? hint(PuzzleState state) {
    if (status(state) != PuzzleStatus.playing) return null;
    Gem? best;
    var bestScore = -1;
    for (final g in freeGems(state)) {
      final score = state.trayCount(g.color);
      if (score > bestScore || (score == bestScore && g.id < best!.id)) {
        best = g;
        bestScore = score;
      }
    }
    return best?.id;
  }
}
