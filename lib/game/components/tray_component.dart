import 'dart:ui';

import 'package:flame/components.dart';

import '../../core/theme/app_colors.dart';
import '../board_layout.dart';

/// The "bracket": 2 rows of 8 slots. Slots beyond the current capacity are
/// drawn locked until "+4 Slots" opens them.
class TrayComponent extends PositionComponent {
  TrayComponent({required this.capacity}) : super(priority: 0);

  int Function() capacity;

  BoardLayout? _layout;
  RRect _bg = RRect.zero;
  final Paint _bgPaint = Paint();
  final Paint _border = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..color = AppColors.gold;
  final Paint _slot = Paint()..color = AppColors.traySlot;
  final Paint _slotShade = Paint()..color = const Color(0x22000000);
  final Paint _locked = Paint()..color = const Color(0xFF2B2745);
  final Paint _lockPaint = Paint()..color = AppColors.gold;
  final Paint _lockShackle = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..color = AppColors.gold;

  void relayout(BoardLayout layout) {
    _layout = layout;
    _bg = RRect.fromRectAndRadius(layout.tray, const Radius.circular(18));
    _bgPaint.shader = Gradient.linear(
      layout.tray.topCenter,
      layout.tray.bottomCenter,
      const [Color(0xFFEDEBE2), AppColors.traySurface],
    );
  }

  @override
  void render(Canvas canvas) {
    final layout = _layout;
    if (layout == null) return;
    canvas
      ..drawRRect(_bg, _bgPaint)
      ..drawRRect(_bg, _border);
    final cap = capacity();
    final r = layout.traySlot * 0.39;
    for (var i = 0; i < BoardLayout.trayCols * BoardLayout.trayRows; i++) {
      final c = layout.trayCenter(i).toOffset();
      if (i < cap) {
        canvas
          ..drawCircle(c + const Offset(0, 1.5), r, _slotShade)
          ..drawCircle(c, r, _slot);
      } else {
        canvas.drawCircle(c, r, _locked);
        final w = r * 0.7;
        canvas
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: c + Offset(0, r * 0.15), width: w, height: w * 0.75),
              Radius.circular(w * 0.15),
            ),
            _lockPaint,
          )
          ..drawArc(
            Rect.fromCenter(center: c - Offset(0, r * 0.2), width: w * 0.62, height: w * 0.75),
            3.14159,
            3.14159,
            false,
            _lockShackle,
          );
      }
    }
  }
}
