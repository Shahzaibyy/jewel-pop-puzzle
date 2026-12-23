import 'dart:ui';

import 'package:flame/components.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/geometry/board_shapes.dart';
import '../board_layout.dart';

/// Static board: colored regions, gold frame and the dark holes gems sit
/// in. Everything is precomputed in [relayout]; render() only draws.
class BoardComponent extends PositionComponent {
  BoardComponent({required this.regionColors}) : super(priority: 0);

  final List<Color> regionColors;

  BoardLayout? _layout;
  final List<Path> _regionPaths = [];
  final List<Paint> _regionPaints = [];
  Path _frame = Path();
  Path _clip = Path();

  /// Board outline; layers above the gems (stones) clip to it.
  Path get clip => _clip;
  final List<Offset> _holes = [];
  double _holeRadius = 0;

  final Paint _divider = Paint()
    ..style = PaintingStyle.stroke
    ..color = AppColors.gold.withValues(alpha: 0.85);
  final Paint _frameStroke = Paint()
    ..style = PaintingStyle.stroke
    ..color = AppColors.gold;
  final Paint _frameGlow = Paint()
    ..style = PaintingStyle.stroke
    ..color = AppColors.gold.withValues(alpha: 0.35)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
  final Paint _holePaint = Paint()..color = const Color(0x59000000);
  final Paint _holeRim = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0x33FFFFFF);
  final Paint _sheen = Paint();

  void relayout(BoardLayout layout) {
    _layout = layout;
    final geo = layout.geometry;
    _regionPaths
      ..clear()
      ..addAll([for (var r = 0; r < geo.regionCount; r++) layout.regionPath(r)]);
    _regionPaints
      ..clear()
      ..addAll([
        for (var r = 0; r < geo.regionCount; r++)
          Paint()..color = regionColors[r % regionColors.length],
      ]);
    final b = layout.board;
    final radius = b.width * 0.05;
    final silhouette = geo.silhouette;
    if (geo.pixels != null) {
      _frame = _pixelOutline(layout);
      _clip = Path()..addRect(b.inflate(2));
    } else if (geo.kind == ShapeKind.quads || geo.kind == ShapeKind.stripes) {
      _frame = Path()..addRRect(RRect.fromRectAndRadius(b, Radius.circular(radius)));
      _clip = _frame;
    } else {
      _frame = Path()..addPolygon(silhouette!.points.map(layout.toScreen).toList(), true);
      _clip = _frame;
    }
    _divider.strokeWidth = (b.width * 0.006).clamp(1.5, 3);
    _frameStroke.strokeWidth = (b.width * 0.014).clamp(3, 6);
    _frameGlow.strokeWidth = _frameStroke.strokeWidth * 3;
    _sheen.shader = Gradient.linear(
      b.topLeft,
      b.bottomRight,
      const [Color(0x22FFFFFF), Color(0x00FFFFFF), Color(0x18000000)],
      const [0, 0.5, 1],
    );
    _holes
      ..clear()
      ..addAll([
        for (var i = 0; i < geo.slotCount; i++) layout.toScreen(geo.slotPositions[i]),
      ]);
    _holeRadius = layout.gemSize * 0.44;
    _holeRim.strokeWidth = (_holeRadius * 0.08).clamp(1, 2);
  }

  /// Outer boundary of a pixel shape: every cell edge that borders an empty
  /// cell. Drawn as one path of segments.
  static Path _pixelOutline(BoardLayout layout) {
    final px = layout.geometry.pixels!;
    final cell = layout.scale / px.cols;
    final o = layout.board.topLeft;
    final path = Path();
    void seg(double x1, double y1, double x2, double y2) {
      path
        ..moveTo(o.dx + x1 * cell, o.dy + y1 * cell)
        ..lineTo(o.dx + x2 * cell, o.dy + y2 * cell);
    }

    for (var r = 0; r < px.rows; r++) {
      for (var c = 0; c < px.cols; c++) {
        if (px.regionAt(c, r) < 0) continue;
        final x = c.toDouble(), y = r.toDouble();
        if (px.regionAt(c, r - 1) < 0) seg(x, y, x + 1, y);
        if (px.regionAt(c, r + 1) < 0) seg(x, y + 1, x + 1, y + 1);
        if (px.regionAt(c - 1, r) < 0) seg(x, y, x, y + 1);
        if (px.regionAt(c + 1, r) < 0) seg(x + 1, y, x + 1, y + 1);
      }
    }
    return path;
  }

  @override
  void render(Canvas canvas) {
    final layout = _layout;
    if (layout == null) return;
    canvas
      ..drawPath(_frame, _frameGlow)
      ..save()
      ..clipPath(_clip);
    for (var i = 0; i < _regionPaths.length; i++) {
      canvas.drawPath(_regionPaths[i], _regionPaints[i]);
    }
    canvas.drawRect(layout.board, _sheen);
    for (final p in _regionPaths) {
      canvas.drawPath(p, _divider);
    }
    canvas.restore();
    for (final h in _holes) {
      canvas
        ..drawCircle(h, _holeRadius, _holePaint)
        ..drawCircle(h, _holeRadius, _holeRim);
    }
    canvas.drawPath(_frame, _frameStroke);
  }
}
