/// What happened during a move, in order. The game layer turns these into
/// flights, particles, sounds and haptics; the rules never depend on them.
sealed class PuzzleEvent {
  const PuzzleEvent();
}

/// A gem left the board for the tray.
class GemToTray extends PuzzleEvent {
  const GemToTray({required this.gemId, required this.fromSlot});
  final int gemId;
  final int fromSlot;
}

/// A gem landed in its home region (from the board or the tray).
class GemHome extends PuzzleEvent {
  const GemHome({required this.gemId, required this.toSlot, required this.fromTray});
  final int gemId;
  final int toSlot;
  final bool fromTray;
}

/// Every slot of a region now holds its own color.
class RegionSorted extends PuzzleEvent {
  const RegionSorted(this.region);
  final int region;
}

class StoneCracked extends PuzzleEvent {
  const StoneCracked(this.region, this.remaining);
  final int region;
  final int remaining;
}

class StoneBroken extends PuzzleEvent {
  const StoneBroken(this.region, {this.byHammer = false});
  final int region;
  final bool byHammer;
}
