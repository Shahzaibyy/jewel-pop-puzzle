import 'dart:ui';

import 'package:flame/components.dart';

import '../domain/geometry/board_shapes.dart';
import '../domain/geometry/vec2.dart';

/// Maps the unit-frame [BoardGeometry] (x in 0..1) and the tray grid into
/// screen space. Rebuilt on every resize; pure maths, no rendering.
class BoardLayout {
  BoardLayout(this.geometry, Vector2 size) {
    const pad = 16.0;
    final width = size.x - pad * 2;
    traySlot = (width - 24) / trayCols;
    final trayHeight = traySlot * trayRows + 20;
    tray = Rect.fromLTWH(pad, size.y - trayHeight - 10, width, trayHeight);

    final area = Rect.fromLTRB(pad + 6, 12, size.x - pad - 6, tray.top - 22);
    // Fit width first; tall boards (long stripes, hearts) fit height instead.
    final s = geometry.height * area.width > area.height ? area.height / geometry.height : area.width;
    scale = s;
    final w = s, h = geometry.height * s;
    board = Rect.fromLTWH(area.center.dx - w / 2, area.center.dy - h / 2, w, h);
    gemSize = geometry.gemRadius * 2 * scale;
    trayGemSize = traySlot * 0.78;
  }

  static const trayCols = 8;
  static const trayRows = 2;

  final BoardGeometry geometry;
  late final Rect board;
  late final Rect tray;
  late final double scale;
  late final double gemSize;
  late final double traySlot;
  late final double trayGemSize;

  Offset toScreen(Vec2 p) => Offset(board.left + p.x * scale, board.top + p.y * scale);

  Vector2 slotCenter(int slot) {
    final o = toScreen(geometry.slotPositions[slot]);
    return Vector2(o.dx, o.dy);
  }

  Vector2 trayCenter(int index) {
    final col = index % trayCols, row = index ~/ trayCols;
    return Vector2(
      tray.left + 12 + traySlot * (col + 0.5),
      tray.top + 10 + traySlot * (row + 0.5),
    );
  }

  Path regionPath(int region) {
    final r = geometry.regions[region];
    final outline = r.outline;
    final path = Path();
    if (outline != null) {
      final pts = outline.points.map(toScreen).toList();
      path.addPolygon(pts, true);
      return path;
    }
    final px = geometry.pixels!;
    final cell = scale / px.cols;
    for (var row = 0; row < px.rows; row++) {
      for (var col = 0; col < px.cols; col++) {
        if (px.regionAt(col, row) == region) {
          path.addRect(Rect.fromLTWH(board.left + col * cell, board.top + row * cell, cell, cell));
        }
      }
    }
    return path;
  }

  /// Region under a screen point, or null.
  int? regionAt(Offset p) {
    final v = Vec2((p.dx - board.left) / scale, (p.dy - board.top) / scale);
    final px = geometry.pixels;
    if (px != null) {
      final r = px.regionAt((v.x * px.cols).floor(), (v.y * px.cols).floor());
      return r < 0 ? null : r;
    }
    for (var i = 0; i < geometry.regions.length; i++) {
      if (geometry.regions[i].outline!.contains(v)) return i;
    }
    return null;
  }
}
