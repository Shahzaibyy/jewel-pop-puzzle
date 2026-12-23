enum PuzzleStatus { playing, won, lost }

/// Why a game was lost.
enum LossReason { bracketFull, outOfMoves }

/// Immutable snapshot of a puzzle. Undo keeps a stack of these.
///
/// Gems have stable ids (0..n-1) so the renderer can animate the exact gem
/// that moved; a gem's color never changes and lives in the rules.
class PuzzleState {
  PuzzleState({
    required List<int> slots,
    required List<int> tray,
    required this.trayCapacity,
    required Map<int, int> stoneHits,
    required this.moves,
    required this.moveLimit,
  }) : slots = List.unmodifiable(slots),
       tray = List.unmodifiable(tray),
       stoneHits = Map.unmodifiable(stoneHits);

  static const hole = -1;

  /// Gem id per board slot, or [hole].
  final List<int> slots;

  /// Gem ids waiting in the tray, left to right.
  final List<int> tray;
  final int trayCapacity;

  /// Remaining hits per stone region. 0 = shattered.
  final Map<int, int> stoneHits;
  final int moves;

  /// Lose when [moves] reaches this without solving. Grows with "+5 Moves".
  final int moveLimit;

  int get movesLeft => moveLimit - moves;

  bool get trayFull => tray.length >= trayCapacity;

  bool isStoneIntact(int region) => (stoneHits[region] ?? 0) > 0;

  int? slotOfGem(int gemId) {
    final i = slots.indexOf(gemId);
    return i < 0 ? null : i;
  }

  PuzzleState copyWith({
    List<int>? slots,
    List<int>? tray,
    int? trayCapacity,
    Map<int, int>? stoneHits,
    int? moves,
    int? moveLimit,
  }) => PuzzleState(
    slots: slots ?? this.slots,
    tray: tray ?? this.tray,
    trayCapacity: trayCapacity ?? this.trayCapacity,
    stoneHits: stoneHits ?? this.stoneHits,
    moves: moves ?? this.moves,
    moveLimit: moveLimit ?? this.moveLimit,
  );

  /// Compact key for search/dedup (solver). Tray order doesn't matter for
  /// legality, so it is sorted by color.
  String key(List<int> gemColor) {
    final b = StringBuffer();
    for (final g in slots) {
      b.writeCharCode(g == hole ? 95 : 65 + gemColor[g]);
    }
    b.write('|');
    final t = [for (final g in tray) gemColor[g]]..sort();
    t.forEach(b.write);
    b.write('|');
    final stones = stoneHits.keys.toList()..sort();
    for (final s in stones) {
      b.write('$s:${stoneHits[s]},');
    }
    return b.toString();
  }
}
