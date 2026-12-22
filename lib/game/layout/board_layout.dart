import 'dart:ui';

import 'package:flame/components.dart';

/// Pure layout math: grid cell -> world position. No rendering, so it is
/// unit-tested and shared by every component.
class BoardLayout {
  BoardLayout({
    required this.columns,
    required this.rows,
    required this.area,
    this.padding = 24,
  }) {
    final usableW = area.width - padding * 2;
    final usableH = area.height - padding * 2;
    cellSize = (usableW / columns) < (usableH / rows)
        ? usableW / columns
        : usableH / rows;
    final gridW = cellSize * columns;
    final gridH = cellSize * rows;
    origin = Vector2(
      area.left + (area.width - gridW) / 2,
      area.top + (area.height - gridH) / 2,
    );
  }

  final int columns;
  final int rows;

  /// Board area in world units.
  final Rect area;
  final double padding;

  late final double cellSize;

  /// Top-left of the grid.
  late final Vector2 origin;

  Vector2 cellCenter(int col, int row) => Vector2(
    origin.x + (col + 0.5) * cellSize,
    origin.y + (row + 0.5) * cellSize,
  );

  Rect cellsRect(int col, int row, int cols, int rows) => Rect.fromLTWH(
    origin.x + col * cellSize,
    origin.y + row * cellSize,
    cols * cellSize,
    rows * cellSize,
  );

  Rect get gridRect =>
      Rect.fromLTWH(origin.x, origin.y, cellSize * columns, cellSize * rows);
}

/// Slot positions for the collection tray.
class TrayLayout {
  const TrayLayout({required this.area, required this.capacity});

  final Rect area;
  final int capacity;

  double get slotSize {
    final byWidth = area.width / capacity;
    return byWidth < area.height ? byWidth : area.height;
  }

  Vector2 slotCenter(int index) {
    final size = slotSize;
    final startX = area.left + (area.width - size * capacity) / 2;
    return Vector2(startX + (index + 0.5) * size, area.top + area.height / 2);
  }
}
