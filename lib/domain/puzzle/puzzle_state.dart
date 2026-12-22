import 'gem.dart';
import 'gem_color.dart';

enum PuzzleStatus { playing, won, lost }

/// Immutable snapshot of a puzzle. Undo keeps a stack of these.
class PuzzleState {
  PuzzleState({
    required List<Gem> board,
    required List<GemColor> tray,
    required this.trayCapacity,
    required Set<String> intactStones,
    required this.moves,
  }) : board = List.unmodifiable(board),
       tray = List.unmodifiable(tray),
       intactStones = Set.unmodifiable(intactStones);

  /// Gems still on the board.
  final List<Gem> board;

  /// Gems in the collection tray, grouped by color.
  final List<GemColor> tray;
  final int trayCapacity;

  /// Stones not yet broken.
  final Set<String> intactStones;
  final int moves;

  bool isLocked(Gem gem) =>
      gem.stoneId != null && intactStones.contains(gem.stoneId);

  Gem? gemById(int id) {
    for (final g in board) {
      if (g.id == id) return g;
    }
    return null;
  }

  int trayCount(GemColor color) => tray.where((c) => c == color).length;

  PuzzleState copyWith({
    List<Gem>? board,
    List<GemColor>? tray,
    int? trayCapacity,
    Set<String>? intactStones,
    int? moves,
  }) => PuzzleState(
    board: board ?? this.board,
    tray: tray ?? this.tray,
    trayCapacity: trayCapacity ?? this.trayCapacity,
    intactStones: intactStones ?? this.intactStones,
    moves: moves ?? this.moves,
  );
}
