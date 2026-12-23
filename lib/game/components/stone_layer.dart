import 'dart:math' as math;
import 'dart:ui' hide TextStyle;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/extensions.dart';
import 'package:flutter/painting.dart' show TextStyle;

import '../../core/theme/app_colors.dart';
import '../board_layout.dart';
import '../game_controller.dart';

/// Stone slabs over locked regions, drawn above the gems. Cracks grow as
/// the stone takes hits. Taps on a stone either smash it (hammer mode) or
/// explain that it is locked.
class StoneLayer extends PositionComponent with TapCallbacks {
  StoneLayer({required this.controller, required this.onLockedTap, required this.clip}) : super(priority: 2);

  /// Board outline to clip slabs to (rounded corners).
  final Path Function() clip;

  final GameController controller;
  final void Function() onLockedTap;

  BoardLayout? _layout;
  final Map<int, Path> _paths = {};
  final Map<int, Path> _cracks = {};
  final Map<int, Offset> _centers = {};

  final Paint _fill = Paint();
  final Paint _edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..color = const Color(0x66000000);
  final Paint _crack = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..color = const Color(0xFFE9DFA8);
  final Paint _lockBg = Paint()..color = const Color(0xFF2B303B);
  final Paint _lockRing = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..color = const Color(0xFF6B7385);
  final Paint _lockBody = Paint()..color = const Color(0xFFB0B7C6);
  final Paint _lockShackle = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4
    ..color = const Color(0xFFB0B7C6);
  final Paint _hammerGlow = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4
    ..color = AppColors.gold;
  late final TextPaint _hits = TextPaint(
    style: TextStyle(
      color: Color(0xFFFFFFFF),
      fontFamily: 'Outfit',
      fontWeight: FontWeight.w800,
      fontSize: 14,
    ),
  );

  void relayout(BoardLayout layout) {
    _layout = layout;
    size = layout.board.bottomRight.toVector2();
    _paths.clear();
    _cracks.clear();
    _centers.clear();
    final rng = math.Random(layout.geometry.slotCount);
    for (final s in controller.level.stones) {
      final path = layout.regionPath(s.region);
      _paths[s.region] = path;
      final b = path.getBounds();
      _centers[s.region] = b.center;
      // A branching crack from the top corner toward the center.
      final crack = Path()..moveTo(b.left + b.width * 0.05, b.top + b.height * 0.05);
      var p = Offset(b.left + b.width * 0.05, b.top + b.height * 0.05);
      for (var i = 0; i < 6; i++) {
        p = Offset.lerp(p, b.center, 0.3)! +
            Offset((rng.nextDouble() - 0.5) * b.width * 0.15, (rng.nextDouble() - 0.5) * b.height * 0.15);
        crack.lineTo(p.dx, p.dy);
        if (i.isOdd) {
          crack
            ..moveTo(p.dx, p.dy)
            ..relativeLineTo(b.width * 0.08, -b.height * 0.05)
            ..moveTo(p.dx, p.dy);
        }
      }
      _cracks[s.region] = crack;
      _fill.shader = Gradient.linear(
        b.topLeft,
        b.bottomRight,
        const [AppColors.stone, AppColors.stoneDark],
      );
    }
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    final o = point.toOffset();
    for (final e in _paths.entries) {
      if (controller.state.isStoneIntact(e.key) && e.value.contains(o)) return true;
    }
    return false;
  }

  @override
  void onTapDown(TapDownEvent event) {
    final o = event.localPosition.toOffset();
    for (final e in _paths.entries) {
      if (!controller.state.isStoneIntact(e.key) || !e.value.contains(o)) continue;
      if (controller.hammerMode) {
        controller.smash(e.key);
      } else {
        onLockedTap();
      }
      return;
    }
  }

  @override
  void render(Canvas canvas) {
    if (_layout == null) return;
    canvas
      ..save()
      ..clipPath(clip());
    _renderStones(canvas);
    canvas.restore();
  }

  void _renderStones(Canvas canvas) {
    for (final s in controller.level.stones) {
      final hits = controller.state.stoneHits[s.region] ?? 0;
      if (hits <= 0) continue;
      final path = _paths[s.region]!;
      canvas
        ..drawPath(path, _fill)
        ..drawPath(path, _edge);
      final damage = 1 - hits / s.hits;
      if (damage > 0) {
        _crack.strokeWidth = 1.5 + damage * 2.5;
        _crack.color = Color.fromRGBO(233, 223, 168, 0.35 + damage * 0.6);
        canvas.drawPath(_cracks[s.region]!, _crack);
      }
      if (controller.hammerMode) canvas.drawPath(path, _hammerGlow);
      final c = _centers[s.region]!;
      final r = math.min(path.getBounds().shortestSide * 0.16, 34.0);
      canvas
        ..drawCircle(c, r, _lockBg)
        ..drawCircle(c, r, _lockRing)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: c + Offset(0, r * 0.15), width: r * 0.9, height: r * 0.7),
            Radius.circular(r * 0.12),
          ),
          _lockBody,
        )
        ..drawArc(
          Rect.fromCenter(center: c - Offset(0, r * 0.2), width: r * 0.6, height: r * 0.7),
          math.pi,
          math.pi,
          false,
          _lockShackle,
        );
      _hits.render(canvas, '$hits', (c + Offset(0, r + 12)).toVector2(), anchor: Anchor.center);
    }
  }
}
