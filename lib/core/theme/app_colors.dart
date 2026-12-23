import 'dart:ui';

import '../../domain/puzzle/palette.dart';

/// Single source of truth for colors, used by both Flutter UI and Flame.
/// Values come from the Figma fill styles.
abstract final class AppColors {
  static const background = Color(0xFF161428);
  static const backgroundTop = Color(0xFF1F1B3A);
  static const surface = Color(0xFF1C1933);
  static const surfaceHigh = Color(0xFF26223F);
  static const outline = Color(0xFFD4A63A);
  static const gold = Color(0xFFF3D677);
  static const goldDeep = Color(0xFFF2C246);
  static const goldDark = Color(0xFFB8860B);
  static const success = Color(0xFF16A877);
  static const successDark = Color(0xFF0E7F59);
  static const danger = Color(0xFFE23D5B);
  static const dangerDark = Color(0xFFA81F3B);
  static const blue = Color(0xFF2F6FE8);
  static const blueDark = Color(0xFF1C4FB8);
  static const lilac = Color(0xFFD9D4F2);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFFB9B3D6);
  static const traySurface = Color(0xFFE5E3D8);
  static const traySlot = Color(0xFFC9C5BA);
  static const hole = Color(0x66000000);
  static const stone = Color(0xFF474D5B);
  static const stoneDark = Color(0xFF353A46);

  /// Region fills per palette, in region order.
  static List<Color> regions(Palette p) => switch (p) {
    Palette.classic => const [
      Color(0xFFE0334F), // red
      Color(0xFF2F6FE8), // blue
      Color(0xFFF2B630), // yellow
      Color(0xFF1FA36A), // green
    ],
    Palette.rainbow => const [
      Color(0xFFE0334F),
      Color(0xFF2F6FE8),
      Color(0xFF1FA36A),
      Color(0xFFF2B630),
      Color(0xFF8E44D8),
      Color(0xFFF07A2A),
    ],
    Palette.sapphire => _shades(const Color(0xFF0A0A78), const Color(0xFF7A7AD6)),
    Palette.rose => _shades(const Color(0xFF7A0A3A), const Color(0xFFE58AB0)),
    Palette.emerald => _shades(const Color(0xFF064D33), const Color(0xFF6FD3A6)),
    Palette.topaz => _shades(const Color(0xFF7A4A04), const Color(0xFFF5CF6A)),
  };

  /// Gem body colors: a brighter take on the region color for hue palettes;
  /// identical shade for single-hue palettes (that's the challenge).
  static List<Color> gems(Palette p) {
    final base = regions(p);
    if (p.isMonochrome) return base;
    return [for (final c in base) Color.lerp(c, const Color(0xFFFFFFFF), 0.12)!];
  }

  static List<Color> _shades(Color dark, Color light) => [
    for (var i = 0; i < 6; i++) Color.lerp(dark, light, i / 5)!,
  ];
}
