import '../geometry/board_shapes.dart';
import '../puzzle/palette.dart';

/// Visual/difficulty tier shown in the HUD ("LEVEL 110 • HARD").
enum LevelTier { normal, hard, special }

/// A stone slab covering one region. Every gem placed in its home region
/// (anywhere on the board) cracks each intact stone by one; at zero it
/// shatters. The hammer booster breaks one instantly.
class StoneDef {
  const StoneDef({required this.region, required this.hits});

  final int region;
  final int hits;

  factory StoneDef.fromJson(Map<String, dynamic> json) =>
      StoneDef(region: json['region'] as int, hits: json['hits'] as int);

  Map<String, dynamic> toJson() => {'region': region, 'hits': hits};
}

/// Static, deterministic level definition.
///
/// [layout] holds the starting gem color for every slot (a color equals the
/// index of the region it belongs to). It is a permutation of the solved
/// board, so every region always has exactly enough gems of its color.
class LevelDef {
  LevelDef({
    required this.id,
    required this.shape,
    required this.regions,
    required this.density,
    required this.palette,
    required this.trayCapacity,
    required this.par,
    required List<int> layout,
    int? moveLimit,
    this.stones = const [],
    this.tier = LevelTier.normal,
    this.collectible,
  }) : layout = List.unmodifiable(layout),
       moveLimit = moveLimit ?? par * 3;

  /// Tray slots drawn on screen (2 rows of 8). Slots above
  /// [trayCapacity] are shown locked until "+4 Slots" opens them.
  static const traySlotsShown = 16;

  final int id;
  final ShapeKind shape;
  final int regions;
  final int density;
  final Palette palette;
  final int trayCapacity;

  /// Optimal move count (Euler bound, or solver result with stones).
  final int par;
  final List<int> layout;

  /// Moves allowed before the level is lost (par plus some slack).
  final int moveLimit;
  final List<StoneDef> stones;
  final LevelTier tier;

  /// Collection item awarded the first time this level is won.
  final String? collectible;

  late final BoardGeometry geometry = BoardShapes.build(
    shape,
    regions: regions,
    density: density,
  );

  int get misplacedCount {
    var n = 0;
    for (var s = 0; s < layout.length; s++) {
      if (layout[s] != geometry.slotRegion[s]) n++;
    }
    return n;
  }

  factory LevelDef.fromJson(Map<String, dynamic> json) => LevelDef(
    id: json['id'] as int,
    shape: ShapeKind.values.byName(json['shape'] as String),
    regions: json['regions'] as int,
    density: json['density'] as int,
    palette: Palette.parse(json['palette'] as String),
    trayCapacity: json['trayCapacity'] as int,
    par: json['par'] as int,
    moveLimit: json['moveLimit'] as int?,
    layout: (json['layout'] as List<dynamic>).cast<int>(),
    stones: (json['stones'] as List<dynamic>? ?? const [])
        .map((e) => StoneDef.fromJson(e as Map<String, dynamic>))
        .toList(),
    tier: LevelTier.values.byName(json['tier'] as String? ?? 'normal'),
    collectible: json['collectible'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'shape': shape.name,
    'regions': regions,
    'density': density,
    'palette': palette.name,
    'trayCapacity': trayCapacity,
    'par': par,
    'moveLimit': moveLimit,
    'layout': layout,
    'stones': stones.map((s) => s.toJson()).toList(),
    'tier': tier.name,
    'collectible': ?collectible,
  };
}
