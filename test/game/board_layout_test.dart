import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/game/layout/board_layout.dart';

void main() {
  test('cells are square and centered in the area', () {
    final layout = BoardLayout(
      columns: 4,
      rows: 2,
      area: const Rect.fromLTWH(0, 0, 448, 448),
    );
    // Width-limited: (448 - 48) / 4 = 100.
    expect(layout.cellSize, 100);
    expect(layout.gridRect.center, const Offset(224, 224));
    final first = layout.cellCenter(0, 0);
    expect(first.x, 24 + 50);
    expect(first.y, 124 + 50);
  });

  test('tray slots are evenly spaced', () {
    const tray = TrayLayout(area: Rect.fromLTWH(0, 0, 700, 100), capacity: 7);
    expect(tray.slotSize, 100);
    expect(tray.slotCenter(0).x, 50);
    expect(tray.slotCenter(6).x, 650);
  });
}
