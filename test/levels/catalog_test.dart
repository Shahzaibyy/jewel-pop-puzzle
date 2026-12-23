import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/domain/levels/level_catalog.dart';
import 'package:jewel_pop/domain/levels/level_solver.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_rules.dart';

void main() {
  test('every level builds, is solvable without boosters, and par matches', () {
    for (var id = 1; id <= LevelCatalog.levelCount; id++) {
      final level = LevelCatalog.level(id);
      final rules = PuzzleRules(level);
      final result = LevelSolver(rules).solve();
      expect(result, isNotNull, reason: 'level $id unsolvable');
      expect(result!.moves, level.par, reason: 'level $id par');
      expect(result.peakTray, lessThanOrEqualTo(level.trayCapacity));
      expect(level.moveLimit, greaterThan(level.par), reason: 'level $id needs slack');
      expect(level.layout.length, level.geometry.slotCount);
      // Euler bound (misplaced + chains) is a true lower bound on moves.
      expect(
        level.par,
        greaterThanOrEqualTo(
          PuzzleRules.eulerPar(level.layout, level.geometry.slotRegion, level.geometry.regionCount),
        ),
        reason: 'level $id par below the Euler bound',
      );
    }
  });

  test('generation is deterministic', () {
    final a = LevelCatalog.level(37).layout;
    expect(a, isNotEmpty);
    expect(LevelCatalog.level(37).layout, a);
  });

  test('summary', () {
    final lines = <String>[];
    for (final id in [1, 2, 5, 8, 10, 15, 20, 24, 32, 42, 50, 60, 77, 100, 110, 150]) {
      final l = LevelCatalog.level(id);
      lines.add('L$id ${l.shape.name} r${l.geometry.regionCount} gems=${l.geometry.slotCount} '
          'mis=${l.misplacedCount} par=${l.par} limit=${l.moveLimit} tray=${l.trayCapacity} '
          'stones=${l.stones.map((s) => '${s.region}:${s.hits}').join(',')} ${l.palette.name} ${l.tier.name}');
    }
    // ignore: avoid_print
    print(lines.join('\n'));
  });
}
