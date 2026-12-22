import 'dart:ui';

import 'package:flame/components.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/puzzle/gem_color.dart';
import '../../domain/puzzle/puzzle_state.dart';
import '../layout/board_layout.dart';

/// Collection tray. Drawn in a single render pass (no child components):
/// the cheapest option for a small, frequently changing strip.
class TrayComponent extends PositionComponent {
  TrayComponent({required this.area});

  final Rect area;
  List<GemColor> _gems = const [];
  int _capacity = 0;

  final Paint _panel = Paint()..color = const Color(0xFFEFEBE3);
  final Paint _slot = Paint()..color = AppColors.traySlot;
  final Paint _gemPaint = Paint();

  void sync(PuzzleState state) {
    _gems = state.tray;
    _capacity = state.trayCapacity;
  }

  @override
  void render(Canvas canvas) {
    if (_capacity == 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(area.inflate(8), const Radius.circular(16)),
      _panel,
    );
    final layout = TrayLayout(area: area, capacity: _capacity);
    final r = layout.slotSize * 0.38;
    for (var i = 0; i < _capacity; i++) {
      final p = layout.slotCenter(i);
      final c = Offset(p.x, p.y);
      canvas.drawCircle(c, r, _slot);
      if (i < _gems.length) {
        _gemPaint.color = AppColors.gem(_gems[i]);
        canvas.drawCircle(c, r * 0.9, _gemPaint);
      }
    }
  }
}
