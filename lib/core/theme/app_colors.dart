import 'dart:ui';

import '../../domain/puzzle/gem_color.dart';

/// Single source of truth for colors, used by both Flutter UI and Flame.
abstract final class AppColors {
  static const background = Color(0xFF15122B);
  static const backgroundTop = Color(0xFF241D45);
  static const surface = Color(0xFF221C3F);
  static const outline = Color(0xFFD9A93B);
  static const gold = Color(0xFFF4C752);
  static const success = Color(0xFF1FA463);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFFB9B3D6);
  static const traySlot = Color(0xFFD8D4CC);
  static const stone = Color(0xFF4A4F5C);

  static Color gem(GemColor color) => switch (color) {
    GemColor.red => const Color(0xFFE53950),
    GemColor.blue => const Color(0xFF2F6FE8),
    GemColor.green => const Color(0xFF26A35A),
    GemColor.yellow => const Color(0xFFF2B630),
    GemColor.purple => const Color(0xFF8E44D8),
    GemColor.orange => const Color(0xFFF07A2A),
  };
}
