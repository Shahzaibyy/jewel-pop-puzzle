import '../puzzle/gem_color.dart';
import 'level_def.dart';
import 'level_solver.dart';

/// Structural checks every shipped level must pass. Run in CI by
/// `tool/validate_levels.dart` and `test/levels/`.
class LevelValidator {
  const LevelValidator();

  List<String> validate(LevelDef level) {
    final errors = <String>[];
    if (level.gems.isEmpty) errors.add('no gems');
    if (level.trayCapacity < level.matchSize) {
      errors.add('trayCapacity must be >= matchSize');
    }
    if (level.par < 1) errors.add('par must be >= 1');

    final ids = <int>{};
    final cells = <int>{};
    final stoneIds = {for (final s in level.stones) s.id};
    for (final g in level.gems) {
      if (!ids.add(g.id)) errors.add('duplicate gem id ${g.id}');
      if (g.col < 0 || g.col >= level.columns || g.row < 0 || g.row >= level.rows) {
        errors.add('gem ${g.id} outside the grid');
      }
      if (!cells.add(g.row * level.columns + g.col)) {
        errors.add('two gems share cell (${g.col}, ${g.row})');
      }
      final stoneId = g.stoneId;
      if (stoneId != null) {
        if (!stoneIds.contains(stoneId)) {
          errors.add('gem ${g.id} references unknown stone $stoneId');
        } else {
          final stone = level.stones.firstWhere((s) => s.id == stoneId);
          if (!stone.covers(g.col, g.row)) {
            errors.add('gem ${g.id} is not under stone $stoneId');
          }
        }
      }
    }

    for (final color in GemColor.values) {
      final n = level.gems.where((g) => g.color == color).length;
      if (n % level.matchSize != 0) {
        errors.add('${color.name}: $n gems, not a multiple of ${level.matchSize}');
      }
    }
    if (level.gems.every((g) => g.stoneId != null)) {
      errors.add('every gem is locked at start');
    }
    if (errors.isEmpty && const LevelSolver().solve(level) == null) {
      errors.add('greedy solver could not win this level');
    }
    return errors;
  }
}
