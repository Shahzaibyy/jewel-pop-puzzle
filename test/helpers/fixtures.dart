import 'package:jewel_pop/domain/levels/level_def.dart';
import 'package:jewel_pop/domain/puzzle/gem.dart';
import 'package:jewel_pop/domain/puzzle/gem_color.dart';

/// 3x2 grid, no stones.
///   row 0: red(1)  red(2)  blue(3)
///   row 1: blue(4) red(5)  blue(6)
LevelDef simpleLevel({int trayCapacity = 4}) => LevelDef(
  id: 900,
  columns: 3,
  rows: 2,
  par: 6,
  trayCapacity: trayCapacity,
  gems: const [
    Gem(id: 1, color: GemColor.red, col: 0, row: 0),
    Gem(id: 2, color: GemColor.red, col: 1, row: 0),
    Gem(id: 3, color: GemColor.blue, col: 2, row: 0),
    Gem(id: 4, color: GemColor.blue, col: 0, row: 1),
    Gem(id: 5, color: GemColor.red, col: 1, row: 1),
    Gem(id: 6, color: GemColor.blue, col: 2, row: 1),
  ],
);

/// Reds free on row 0; blues locked under stone s1 on row 1.
LevelDef stoneLevel() => const LevelDef(
  id: 901,
  columns: 3,
  rows: 2,
  par: 6,
  trayCapacity: 4,
  gems: [
    Gem(id: 1, color: GemColor.red, col: 0, row: 0),
    Gem(id: 2, color: GemColor.red, col: 1, row: 0),
    Gem(id: 3, color: GemColor.red, col: 2, row: 0),
    Gem(id: 4, color: GemColor.blue, col: 0, row: 1, stoneId: 's1'),
    Gem(id: 5, color: GemColor.blue, col: 1, row: 1, stoneId: 's1'),
    Gem(id: 6, color: GemColor.blue, col: 2, row: 1, stoneId: 's1'),
  ],
  stones: [Stone(id: 's1', col: 0, row: 1, cols: 3, rows: 1)],
);
