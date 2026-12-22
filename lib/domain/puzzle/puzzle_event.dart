import 'gem_color.dart';

/// What happened during a move, in order. The game layer turns these into
/// sounds, haptics and particles; the rules never depend on them.
sealed class PuzzleEvent {
  const PuzzleEvent();
}

class GemCollected extends PuzzleEvent {
  const GemCollected(this.gemId, this.traySlot);
  final int gemId;
  final int traySlot;
}

class GemsMatched extends PuzzleEvent {
  const GemsMatched(this.color, this.count);
  final GemColor color;
  final int count;
}

class StoneBroken extends PuzzleEvent {
  const StoneBroken(this.stoneId);
  final String stoneId;
}
