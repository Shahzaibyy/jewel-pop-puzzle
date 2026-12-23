import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/domain/levels/level_catalog.dart';
import 'package:jewel_pop/game/board_layout.dart';

void main() {
  test('every level lays out inside the game area on common phone sizes', () {
    final sizes = [Vector2(360, 520), Vector2(412, 640), Vector2(390, 700), Vector2(600, 520)];
    for (var id = 1; id <= LevelCatalog.levelCount; id++) {
      final geo = LevelCatalog.level(id).geometry;
      for (final size in sizes) {
        final layout = BoardLayout(geo, size);
        expect(layout.board.left, greaterThanOrEqualTo(0), reason: 'level $id $size');
        expect(layout.board.right, lessThanOrEqualTo(size.x), reason: 'level $id $size');
        expect(layout.board.top, greaterThanOrEqualTo(0), reason: 'level $id $size');
        expect(layout.board.bottom, lessThanOrEqualTo(layout.tray.top), reason: 'level $id $size');
        expect(layout.gemSize, greaterThan(10), reason: 'level $id $size: gems too small to tap');
      }
    }
  });
}
