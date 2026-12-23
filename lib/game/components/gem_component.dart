import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/animation.dart';

/// One gem. Knows nothing about rules: it renders its image, moves to the
/// target the game gives it, and reports taps.
class GemComponent extends SpriteComponent with TapCallbacks {
  GemComponent({required this.gemId, required Sprite sprite, required this.onTapped})
    : super(sprite: sprite, anchor: Anchor.center, priority: 1);

  final int gemId;
  final void Function(int gemId) onTapped;

  Vector2? _target;
  double _targetScale = 1;
  Effect? _move;
  Effect? _scale;
  bool hiddenUnderStone = false;

  /// Moves to [target] at [scaleTo]; animates if [animate], else snaps.
  void goTo(Vector2 target, double scaleTo, {required bool animate, double delay = 0}) {
    final same = _target != null && _target!.distanceTo(target) < 0.5 && _targetScale == scaleTo;
    if (same) return;
    _target = target.clone();
    _targetScale = scaleTo;
    _move?.removeFromParent();
    _scale?.removeFromParent();
    if (!animate) {
      position.setFrom(target);
      scale.setAll(scaleTo);
      return;
    }
    priority = 5; // fly above everything else
    final dist = position.distanceTo(target);
    final duration = (0.18 + dist / 2600).clamp(0.18, 0.42);
    add(
      _move = MoveToEffect(
        target,
        EffectController(duration: duration, curve: Curves.easeInOutCubic, startDelay: delay),
        onComplete: () {
          priority = 1;
          add(
            SequenceEffect([
              ScaleEffect.to(Vector2.all(scaleTo * 1.18), EffectController(duration: 0.07)),
              ScaleEffect.to(Vector2.all(scaleTo), EffectController(duration: 0.09)),
            ]),
          );
        },
      ),
    );
    add(
      _scale = ScaleEffect.to(
        Vector2.all(scaleTo),
        EffectController(duration: duration, startDelay: delay),
      ),
    );
  }

  /// Small side-to-side shake for a refused tap.
  void shake() {
    add(
      MoveEffect.by(
        Vector2(6, 0),
        EffectController(duration: 0.05, reverseDuration: 0.05, repeatCount: 2),
      ),
    );
  }

  @override
  void render(Canvas canvas) {
    if (hiddenUnderStone) return;
    super.render(canvas);
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    if (hiddenUnderStone) return false;
    // Slightly generous circular hit area for small boards.
    final c = size / 2;
    return point.distanceTo(c) <= size.x * 0.62;
  }

  @override
  void onTapDown(TapDownEvent event) => onTapped(gemId);
}
