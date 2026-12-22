import 'dart:ui';

import 'package:flame/components.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/levels/level_def.dart';
import '../../domain/puzzle/puzzle_state.dart';
import '../layout/board_layout.dart';
import 'gem_component.dart';
import 'stone_component.dart';

/// Board frame, sockets, gems and stones. Reconciles its children against
/// the latest [PuzzleState] (like a widget rebuild, but only diffs).
class BoardComponent extends PositionComponent {
  BoardComponent({required this.layout, required this.level});

  final BoardLayout layout;
  final LevelDef level;

  final Map<int, GemComponent> _gems = {};
  final Map<String, StoneComponent> _stones = {};

  late final RRect _frame = RRect.fromRectAndRadius(
    layout.gridRect.inflate(14),
    const Radius.circular(24),
  );
  final Paint _framePaint = Paint()..color = AppColors.surface;
  final Paint _frameBorder = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5
    ..color = AppColors.outline;
  final Paint _socket = Paint()..color = const Color(0x33000000);

  @override
  void render(Canvas canvas) {
    canvas
      ..drawRRect(_frame, _framePaint)
      ..drawRRect(_frame, _frameBorder);
    final r = layout.cellSize * 0.42;
    for (final g in level.gems) {
      final p = layout.cellCenter(g.col, g.row);
      canvas.drawCircle(Offset(p.x, p.y), r, _socket);
    }
  }

  void sync(PuzzleState state, {int? hinted}) {
    final onBoard = {for (final g in state.board) g.id: g};

    // Remove gems that left the board.
    for (final id in _gems.keys.toList()) {
      if (!onBoard.containsKey(id)) _gems.remove(id)!.collect();
    }
    // Add gems that are new (start of level, undo, restart).
    for (final g in state.board) {
      final gem = _gems.putIfAbsent(g.id, () {
        final c = GemComponent(
          gem: g,
          position: layout.cellCenter(g.col, g.row),
          diameter: layout.cellSize * 0.78,
        );
        add(c);
        return c;
      });
      gem
        ..locked = state.isLocked(g)
        ..setHinted(g.id == hinted);
    }

    // Stones sit above gems (higher priority).
    for (final stone in level.stones) {
      final intact = state.intactStones.contains(stone.id);
      final existing = _stones[stone.id];
      if (intact && existing == null) {
        final c = StoneComponent(
          rect: layout.cellsRect(stone.col, stone.row, stone.cols, stone.rows),
        );
        _stones[stone.id] = c;
        add(c);
      } else if (!intact && existing != null) {
        _stones.remove(stone.id)!.shatter();
      }
    }
  }
}
