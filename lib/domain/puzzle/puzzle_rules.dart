import '../levels/level_def.dart';
import 'puzzle_event.dart';
import 'puzzle_state.dart';

/// A player action: tap a board slot, or tap a gem in the tray.
sealed class Move {
  const Move();
}

class BoardMove extends Move {
  const BoardMove(this.slot);
  final int slot;

  @override
  bool operator ==(Object other) => other is BoardMove && other.slot == slot;
  @override
  int get hashCode => slot.hashCode;
  @override
  String toString() => 'Board($slot)';
}

class TrayMove extends Move {
  const TrayMove(this.index);
  final int index;

  @override
  bool operator ==(Object other) => other is TrayMove && other.index == index;
  @override
  int get hashCode => ~index.hashCode;
  @override
  String toString() => 'Tray($index)';
}

class MoveResult {
  const MoveResult(this.state, this.events);
  final PuzzleState state;
  final List<PuzzleEvent> events;
}

/// Pure sorting rules. No Flutter, no Flame, no I/O.
///
/// 1. Each region owns one color. A gem is misplaced when it sits in a
///    region of another color.
/// 2. Tap a misplaced gem: it lifts out (leaving a hole) and flies straight
///    into a hole of its home region if there is one, else into the tray.
/// 3. Tap a tray gem: it flies into a hole of its home region.
/// 4. Stones lock a region (no lifting, no landing) until enough gems have
///    been placed home, or the hammer smashes them.
/// 5. Won when every slot holds its own color. Lost when nothing is legal.
///
/// Optimal play: every misplaced gem is a directed edge
/// (region it sits in -> its home region). In-degree equals out-degree for
/// every region, so each connected component has an Euler circuit: one
/// tray trip opens a chain of direct moves that closes with one tray tap.
/// Par = misplaced gems + components (see [eulerPar]).
class PuzzleRules {
  PuzzleRules(this.level)
    : slotRegion = level.geometry.slotRegion,
      gemColor = List.unmodifiable(level.layout);

  final LevelDef level;
  final List<int> slotRegion;

  /// Color of gem id i (gem i starts in slot i).
  final List<int> gemColor;

  PuzzleState initialState() => PuzzleState(
    slots: [for (var i = 0; i < level.layout.length; i++) i],
    tray: const [],
    trayCapacity: level.trayCapacity,
    stoneHits: {for (final s in level.stones) s.region: s.hits},
    moves: 0,
    moveLimit: level.moveLimit,
  );

  bool isMisplaced(PuzzleState s, int slot) {
    final g = s.slots[slot];
    return g != PuzzleState.hole && gemColor[g] != slotRegion[slot];
  }

  /// Holes of [region] that can receive a gem right now.
  List<int> openHoles(PuzzleState s, int region) {
    if (s.isStoneIntact(region)) return const [];
    return [
      for (final slot in level.geometry.regions[region].slots)
        if (s.slots[slot] == PuzzleState.hole) slot,
    ];
  }

  bool canMove(PuzzleState s, Move m) {
    if (s.movesLeft <= 0 || isSolved(s)) return false;
    switch (m) {
      case BoardMove(:final slot):
        if (slot < 0 || slot >= s.slots.length) return false;
        if (!isMisplaced(s, slot)) return false;
        if (s.isStoneIntact(slotRegion[slot])) return false;
        final home = gemColor[s.slots[slot]];
        return openHoles(s, home).isNotEmpty || !s.trayFull;
      case TrayMove(:final index):
        if (index < 0 || index >= s.tray.length) return false;
        return openHoles(s, gemColor[s.tray[index]]).isNotEmpty;
    }
  }

  List<Move> legalMoves(PuzzleState s) {
    if (isSolved(s) || s.movesLeft <= 0) return const [];
    return [
      for (var i = 0; i < s.slots.length; i++)
        if (_boardLegal(s, i)) BoardMove(i),
      for (var i = 0; i < s.tray.length; i++)
        if (openHoles(s, gemColor[s.tray[i]]).isNotEmpty) TrayMove(i),
    ];
  }

  bool _boardLegal(PuzzleState s, int slot) {
    if (!isMisplaced(s, slot) || s.isStoneIntact(slotRegion[slot])) return false;
    return !s.trayFull || openHoles(s, gemColor[s.slots[slot]]).isNotEmpty;
  }

  bool isSolved(PuzzleState s) {
    if (s.tray.isNotEmpty) return false;
    for (var i = 0; i < s.slots.length; i++) {
      final g = s.slots[i];
      if (g == PuzzleState.hole || gemColor[g] != slotRegion[i]) return false;
    }
    return true;
  }

  bool isRegionSorted(PuzzleState s, int region) {
    for (final slot in level.geometry.regions[region].slots) {
      final g = s.slots[slot];
      if (g == PuzzleState.hole || gemColor[g] != region) return false;
    }
    return true;
  }

  PuzzleStatus status(PuzzleState s) {
    if (isSolved(s)) return PuzzleStatus.won;
    if (s.movesLeft <= 0) return PuzzleStatus.lost;
    for (var i = 0; i < s.slots.length; i++) {
      if (_boardLegal(s, i)) return PuzzleStatus.playing;
    }
    for (final g in s.tray) {
      if (openHoles(s, gemColor[g]).isNotEmpty) return PuzzleStatus.playing;
    }
    return PuzzleStatus.lost;
  }

  /// Why [s] is lost (only meaningful when [status] is lost).
  LossReason lossReason(PuzzleState s) =>
      s.movesLeft <= 0 ? LossReason.outOfMoves : LossReason.bracketFull;

  MoveResult apply(PuzzleState s, Move m, {bool countMove = true}) {
    if (!canMove(s, m)) throw StateError('Illegal move $m');
    final slots = List<int>.of(s.slots);
    final tray = List<int>.of(s.tray);
    final events = <PuzzleEvent>[];
    var stones = s.stoneHits;
    int placedRegion;

    switch (m) {
      case BoardMove(:final slot):
        final gem = slots[slot];
        final home = gemColor[gem];
        slots[slot] = PuzzleState.hole;
        final holes = openHoles(s, home);
        if (holes.isEmpty) {
          tray.add(gem);
          events.add(GemToTray(gemId: gem, fromSlot: slot));
          return MoveResult(
            s.copyWith(slots: slots, tray: tray, moves: s.moves + (countMove ? 1 : 0)),
            events,
          );
        }
        final target = _nearestHole(holes, slot);
        slots[target] = gem;
        events.add(GemHome(gemId: gem, toSlot: target, fromTray: false));
        placedRegion = home;
      case TrayMove(:final index):
        final gem = tray.removeAt(index);
        final home = gemColor[gem];
        final target = openHoles(s, home).first;
        slots[target] = gem;
        events.add(GemHome(gemId: gem, toSlot: target, fromTray: true));
        placedRegion = home;
    }

    var next = s.copyWith(slots: slots, tray: tray, moves: s.moves + (countMove ? 1 : 0));
    if (isRegionSorted(next, placedRegion)) events.add(RegionSorted(placedRegion));

    // Every gem placed home chips all intact stones.
    if (stones.values.any((h) => h > 0)) {
      final cracked = Map<int, int>.of(stones);
      for (final e in stones.entries) {
        if (e.value <= 0) continue;
        cracked[e.key] = e.value - 1;
        events.add(
          e.value - 1 == 0 ? StoneBroken(e.key) : StoneCracked(e.key, e.value - 1),
        );
      }
      stones = cracked;
      next = next.copyWith(stoneHits: stones);
    }
    return MoveResult(next, events);
  }

  /// Hammer: shatters the stone on [region].
  MoveResult smash(PuzzleState s, int region) {
    if (!s.isStoneIntact(region)) throw StateError('No stone on $region');
    return MoveResult(
      s.copyWith(stoneHits: {...s.stoneHits, region: 0}),
      [StoneBroken(region, byHammer: true)],
    );
  }

  int _nearestHole(List<int> holes, int fromSlot) {
    final p = level.geometry.slotPositions[fromSlot];
    var best = holes.first;
    var bestD = double.infinity;
    for (final h in holes) {
      final d = level.geometry.slotPositions[h].distanceTo(p);
      if (d < bestD) {
        bestD = d;
        best = h;
      }
    }
    return best;
  }

  /// Minimum moves for a stone-free board: misplaced gems plus one closing
  /// tray tap per connected component of the misplacement graph.
  static int eulerPar(List<int> layout, List<int> slotRegion, int regionCount) {
    final parent = List<int>.generate(regionCount, (i) => i);
    int find(int x) {
      while (parent[x] != x) {
        parent[x] = parent[parent[x]];
        x = parent[x];
      }
      return x;
    }

    var misplaced = 0;
    final touched = <int>{};
    for (var s = 0; s < layout.length; s++) {
      final from = slotRegion[s], to = layout[s];
      if (from == to) continue;
      misplaced++;
      touched
        ..add(from)
        ..add(to);
      parent[find(from)] = find(to);
    }
    final components = {for (final r in touched) find(r)}.length;
    return misplaced + components;
  }
}
