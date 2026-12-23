import '../levels/level_catalog.dart';

/// Special-level shapes for the Collection screen.
class CollectibleShape {
  const CollectibleShape(this.id, this.name, this.level);
  final String id;
  final String name;
  final int level;
}

abstract final class ShapeCollection {
  static final all = [
    for (final e in LevelCatalog.collectibles.entries)
      CollectibleShape(e.value, _names[e.value]!, e.key),
  ]..sort((a, b) => a.level.compareTo(b.level));

  static const _names = {
    'pink_heart': 'Pink Heart',
    'blue_fox': 'Blue Fox',
    'green_diamond': 'Green Diamond',
    'rainbow_star': 'Rainbow Star',
    'royal_crown': 'Royal Crown',
    'butterfly': 'Butterfly',
  };
}

/// Map chests: one after every [every] levels, opened with stars.
abstract final class MapChests {
  static const every = 5;
  static const coins = 100;

  static int starsNeeded(int chest) => chest * 12;
  static int afterLevel(int chest) => chest * every;
}
