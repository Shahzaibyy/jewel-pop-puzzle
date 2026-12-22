import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/animation.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/puzzle/gem.dart';
import '../jewel_pop_game.dart';

/// One tappable gem. Drawn procedurally (gradient + highlight) so the
/// boilerplate runs without art; swap [render] for a Sprite later.
class GemComponent extends PositionComponent
    with TapCallbacks, HasGameReference<JewelPopGame> {
  GemComponent({required this.gem, required super.position, required double diameter})
    : super(size: Vector2.all(diameter), anchor: Anchor.center);

  final Gem gem;
  bool locked = false;
  Effect? _hintEffect;

  late final ui.Paint _body = ui.Paint()
    ..shader = ui.Gradient.radial(
      ui.Offset(size.x * 0.38, size.y * 0.35),
      size.x * 0.65,
      [
        const ui.Color(0xFFFFFFFF),
        AppColors.gem(gem.color),
        _darken(AppColors.gem(gem.color)),
      ],
      [0.0, 0.35, 1.0],
    );
  final ui.Paint _rim = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 2
    ..color = const ui.Color(0x55000000);
  final ui.Paint _lockedVeil = ui.Paint()..color = const ui.Color(0x99000000);

  @override
  void render(ui.Canvas canvas) {
    final c = ui.Offset(size.x / 2, size.y / 2);
    final r = size.x / 2;
    canvas
      ..drawCircle(c, r, _body)
      ..drawCircle(c, r - 1, _rim);
    if (locked) canvas.drawCircle(c, r, _lockedVeil);
  }

  /// Circular hit area instead of the default bounding box.
  @override
  bool containsLocalPoint(Vector2 point) =>
      point.distanceTo(size / 2) <= size.x / 2;

  @override
  void onTapDown(TapDownEvent event) {
    if (!game.controller.tap(gem.id)) _shake();
  }

  void setHinted(bool value) {
    if (value && _hintEffect == null) {
      _hintEffect = ScaleEffect.to(
        Vector2.all(1.15),
        EffectController(duration: 0.4, reverseDuration: 0.4, infinite: true),
      );
      add(_hintEffect!);
    } else if (!value && _hintEffect != null) {
      _hintEffect!.removeFromParent();
      _hintEffect = null;
      scale = Vector2.all(1);
    }
  }

  /// Plays the collect animation, then removes itself.
  void collect() {
    setHinted(false);
    add(
      ScaleEffect.to(
        Vector2.zero(),
        EffectController(duration: 0.18, curve: Curves.easeIn),
        onComplete: removeFromParent,
      ),
    );
  }

  void _shake() {
    add(
      MoveByEffect(
        Vector2(6, 0),
        EffectController(duration: 0.05, reverseDuration: 0.05, repeatCount: 2),
      ),
    );
  }

  static ui.Color _darken(ui.Color c) => ui.Color.from(
    alpha: c.a,
    red: c.r * 0.55,
    green: c.g * 0.55,
    blue: c.b * 0.55,
  );
}
