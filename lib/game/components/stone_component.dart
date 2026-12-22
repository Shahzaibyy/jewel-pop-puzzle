import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';

import '../../core/theme/app_colors.dart';

/// Stone slab locking the gems beneath it until the hammer breaks it.
class StoneComponent extends PositionComponent {
  StoneComponent({required Rect rect})
    : super(
        position: Vector2(rect.center.dx, rect.center.dy),
        size: Vector2(rect.width, rect.height),
        anchor: Anchor.center,
        priority: 10,
      );

  final Paint _fill = Paint()..color = AppColors.stone.withValues(alpha: 0.92);
  final Paint _border = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..color = const Color(0xFF2B2F38);

  @override
  void render(Canvas canvas) {
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      const Radius.circular(18),
    );
    canvas
      ..drawRRect(r, _fill)
      ..drawRRect(r, _border);
  }

  void shatter() {
    add(
      ScaleEffect.to(
        Vector2.zero(),
        EffectController(duration: 0.25),
        onComplete: removeFromParent,
      ),
    );
  }
}
