import 'package:material_ui/material_ui.dart';

import '../../domain/progression/gem_collection.dart';

/// Art lookups for gemstones and collection shapes.
abstract final class CollectionArt {
  static String gemstoneName(Gemstone g) => switch (g) {
    Gemstone.ruby => 'Ruby',
    Gemstone.diamond => 'Diamond',
    Gemstone.emerald => 'Emerald',
    Gemstone.sapphire => 'Sapphire',
    Gemstone.amethyst => 'Amethyst',
    Gemstone.topaz => 'Golden Topaz',
  };

  static Widget gemstone(Gemstone g, {required bool unlocked, double size = 72}) {
    final path = switch ((g, unlocked)) {
      (Gemstone.ruby, true) => 'stone_ruby',
      (Gemstone.diamond, _) => 'stone_diamond_partial',
      (Gemstone.emerald, true) => 'gem_emerald',
      (Gemstone.sapphire, true) => 'gem_sapphire',
      (Gemstone.topaz, true) => 'gem_topaz',
      (Gemstone.amethyst, true) => 'gem_sapphire',
      (Gemstone.ruby, false) => 'stone_topaz_locked',
      (Gemstone.emerald, false) => 'stone_emerald_locked',
      (Gemstone.sapphire, false) => 'stone_sapphire_locked',
      (Gemstone.amethyst, false) => 'stone_amethyst_locked',
      (Gemstone.topaz, false) => 'stone_topaz_locked',
    };
    Widget img = Image.asset('assets/images/ui/$path.png', height: size, fit: BoxFit.contain);
    if (g == Gemstone.amethyst && unlocked) {
      img = ColorFiltered(
        colorFilter: const ColorFilter.mode(Color(0xFF9B59D6), BlendMode.modulate),
        child: img,
      );
    }
    if (g == Gemstone.diamond && !unlocked) img = Opacity(opacity: 0.9, child: img);
    return img;
  }

  static Widget shape(String id, {required bool collected, double size = 84}) {
    final path = switch (id) {
      'pink_heart' => 'shape_pink_heart',
      'blue_fox' => 'shape_blue_fox',
      'green_diamond' => 'shape_green_diamond',
      'rainbow_star' => 'shape_rainbow_star',
      'royal_crown' => 'shape_crown_locked',
      _ => 'shape_butterfly_locked',
    };
    final img = Image.asset('assets/images/ui/$path.png', height: size, fit: BoxFit.contain);
    if (collected) return img;
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        0.2, 0.2, 0.2, 0, 0, //
        0.2, 0.2, 0.2, 0, 0, //
        0.25, 0.25, 0.3, 0, 0, //
        0, 0, 0, 0.6, 0,
      ]),
      child: img,
    );
  }
}
