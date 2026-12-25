// Prints tray size, par and move limit for every level.
//   dart run tool/difficulty_report.dart
// ignore_for_file: avoid_print
import 'package:jewel_pop/domain/levels/level_catalog.dart';

void main() {
  final trays = <int, int>{};
  for (var id = 1; id <= LevelCatalog.levelCount; id++) {
    final l = LevelCatalog.level(id);
    trays[l.trayCapacity] = (trays[l.trayCapacity] ?? 0) + 1;
    if (id % 10 == 0 || id <= 5) {
      print('L$id tray ${l.trayCapacity} par ${l.par} limit ${l.moveLimit} '
          'stones ${l.stones.length}');
    }
  }
  print('tray sizes: $trays');
}
