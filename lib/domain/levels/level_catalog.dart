import '../geometry/board_shapes.dart';
import '../puzzle/palette.dart';
import '../puzzle/puzzle_rules.dart';
import 'level_def.dart';
import 'level_solver.dart';

/// Every level, built deterministically from its id. No level files to ship
/// or keep in sync: the same id always gives the same board, and the solver
/// proves each one is winnable without boosters before it is returned.
///
/// Difficulty curve (the levers, in order of strength):
/// - move limit: par plus a slack that shrinks from ~35% to ~8% (HARD
///   levels get 70% of that), so every careless tray trip hurts;
/// - bracket size 6 → 3 (one less on HARD levels, never below 3);
/// - share of misplaced gems (30% → 65%);
/// - stones from level 6, two stones on later levels, more hits;
/// - single-hue palettes on HARD levels (shades instead of hues);
/// - board size (gem count).
abstract final class LevelCatalog {
  static const levelCount = 150;

  /// Levels that award a shape for the collection the first time they are won.
  static const collectibles = <int, String>{
    15: 'pink_heart',
    24: 'blue_fox',
    32: 'green_diamond',
    42: 'rainbow_star',
    50: 'royal_crown',
    60: 'butterfly',
  };

  static final Map<int, LevelDef> _cache = {};

  static LevelDef level(int id) {
    RangeError.checkValueInInterval(id, 1, levelCount, 'id');
    return _cache[id] ??= _build(id);
  }

  static LevelTier tierOf(int id) {
    if (collectibles.containsKey(id)) return LevelTier.special;
    if (id >= 10 && (id % 10 == 0 || (id > 100 && id % 3 == 0))) return LevelTier.hard;
    return LevelTier.normal;
  }

  static LevelDef _build(int id) {
    final tier = tierOf(id);
    final spec = _spec(id, tier);
    // Try successive seeds until the solver proves the level winnable
    // within the tray. Deterministic: same id → same seed sequence.
    // If the tray is too tight for any layout, allow one more slot.
    for (var extraTray = 0; extraTray < 4; extraTray++) {
      for (var attempt = 0; attempt < 48; attempt++) {
        final rng = _Rng(id * 7919 + attempt * 104729 + extraTray * 15485863);
        final level = _generate(id, spec, tier, rng, extraTray);
        if (level != null) return level;
      }
    }
    throw StateError('Level $id: no solvable layout found');
  }

  static _Spec _spec(int id, LevelTier tier) {
    final collectible = collectibles[id];
    if (collectible != null) {
      return switch (collectible) {
        'pink_heart' => const _Spec(ShapeKind.heart, 4, 8, 0.45),
        'blue_fox' => const _Spec(ShapeKind.fox, 5, 0, 0.40),
        'green_diamond' => const _Spec(ShapeKind.diamond, 5, 10, 0.45),
        'rainbow_star' => const _Spec(ShapeKind.star, 5, 12, 0.45),
        'royal_crown' => const _Spec(ShapeKind.crown, 5, 0, 0.45),
        _ => const _Spec(ShapeKind.butterfly, 6, 0, 0.45),
      };
    }
    if (id == 1) return const _Spec(ShapeKind.quads, 4, 2, 0.25);
    if (id <= 4) return _Spec(ShapeKind.quads, 4, 3, 0.24 + id * 0.04);

    final t = ((id - 5) / (levelCount - 5)).clamp(0.0, 1.0);
    final share = 0.30 + 0.32 * t + (tier == LevelTier.hard ? 0.05 : 0);
    const cycle = [
      ShapeKind.quads,
      ShapeKind.stripes,
      ShapeKind.quads,
      ShapeKind.heart,
      ShapeKind.stripes,
      ShapeKind.star,
      ShapeKind.quads,
      ShapeKind.diamond,
      ShapeKind.fox,
      ShapeKind.heart,
      ShapeKind.crown,
      ShapeKind.butterfly,
    ];
    // Pixel shapes only after the player has collected them once.
    var shape = cycle[id % cycle.length];
    if ((shape == ShapeKind.fox && id < 24) ||
        (shape == ShapeKind.crown && id < 50) ||
        (shape == ShapeKind.butterfly && id < 60)) {
      shape = ShapeKind.stripes;
    }
    final regions = switch (shape) {
      ShapeKind.quads => 4,
      ShapeKind.star || ShapeKind.diamond => 5,
      // Outer heart stripes get too thin for gems beyond 5 colors.
      ShapeKind.heart => id < 30 ? 4 : 5,
      _ => id < 30 ? 4 : (id < 80 ? 5 : 6),
    };
    final grow = (t * 3).floor();
    final density = switch (shape) {
      ShapeKind.quads => (3 + grow).clamp(3, 5),
      ShapeKind.stripes => (6 + grow).clamp(6, 9),
      ShapeKind.heart => 8,
      ShapeKind.star => (12 + grow).clamp(12, 14),
      ShapeKind.diamond => (9 + grow).clamp(9, 11),
      _ => 0,
    };
    return _Spec(shape, regions, density, share);
  }

  static LevelDef? _generate(int id, _Spec spec, LevelTier tier, _Rng rng, int extraTray) {
    final regions = BoardShapes.fixedRegions(spec.shape) == 0
        ? spec.regions
        : BoardShapes.fixedRegions(spec.shape);
    final palette = _palette(id, tier, regions);
    final probe = LevelDef(
      id: id,
      shape: spec.shape,
      regions: regions,
      density: spec.density,
      palette: palette,
      trayCapacity: 8,
      par: 0,
      layout: const [],
    );
    final geo = probe.geometry;
    final n = geo.slotCount;
    if (geo.regions.any((r) => r.slots.length < 2)) return null;

    // Choose which slots start misplaced, then derange their colors so none
    // of them lands back in its own region. Constructive multiset
    // derangement: group the picked slots by region (regions in random
    // order, slots shuffled), then rotate the color list by the largest
    // group size. Valid whenever no region owns more than half the picks.
    final target = (n * spec.share).round().clamp(4, n);
    final order = List<int>.generate(n, (i) => i);
    rng.shuffle(order);
    final picked = order.take(target).toList();
    final regionOrder = List<int>.generate(regions, (i) => i);
    rng.shuffle(regionOrder);
    final rank = {for (var i = 0; i < regions; i++) regionOrder[i]: i};
    picked.sort((x, y) => rank[geo.slotRegion[x]]!.compareTo(rank[geo.slotRegion[y]]!));
    final counts = List.filled(regions, 0);
    for (final s in picked) {
      counts[geo.slotRegion[s]]++;
    }
    final shift = counts.reduce((a, b) => a > b ? a : b);
    if (shift * 2 > picked.length) return null;
    final colors = [
      for (var i = 0; i < picked.length; i++)
        geo.slotRegion[picked[(i + shift) % picked.length]],
    ];
    final layout = List<int>.of(geo.slotRegion);
    for (var i = 0; i < picked.length; i++) {
      layout[picked[i]] = colors[i];
    }

    final stones = <StoneDef>[];
    final stoneLevel = id >= 6 && tier != LevelTier.special && (id % 3 == 0 || id % 5 == 0 || id % 7 == 0);
    if (stoneLevel) {
      final par = PuzzleRules.eulerPar(layout, geo.slotRegion, regions);
      // Back off as retries widen: tray first, then fewer stones.
      final wanted = id >= 60 && id % 2 == 0 ? 2 : 1;
      final count = (wanted - (extraTray >= 2 ? extraTray - 1 : 0)).clamp(0, wanted);
      final picked = <int>{};
      while (picked.length < count) {
        picked.add(rng.nextInt(regions));
      }
      var k = 0;
      for (final region in picked) {
        // Second stone takes longer to crack.
        final hits = (par * (0.3 + 0.15 * k)).round().clamp(3, 18);
        stones.add(StoneDef(region: region, hits: hits));
        k++;
      }
    }

    final t = ((id - 1) / (levelCount - 1)).clamp(0.0, 1.0);
    final baseTray = id <= 3 ? 6 : (id < 15 ? 5 : (id < 90 ? 4 : 3));
    final tray = (tier == LevelTier.hard ? (baseTray - 1).clamp(3, 6) : baseTray) + extraTray;
    final level = LevelDef(
      id: id,
      shape: spec.shape,
      regions: regions,
      density: spec.density,
      palette: palette,
      trayCapacity: tray,
      par: 0,
      moveLimit: 1 << 20, // unlimited while the solver measures par
      layout: layout,
      stones: stones,
      tier: tier,
      collectible: collectibles[id],
    );
    final result = LevelSolver(PuzzleRules(level)).solve();
    if (result == null) return null;
    final par = result.moves;
    var slackShare = 0.35 - 0.27 * t;
    if (tier == LevelTier.hard) slackShare *= 0.7;
    final slack = id <= 3 ? par : (par * slackShare).ceil().clamp(2, 999);
    return LevelDef(
      id: id,
      shape: spec.shape,
      regions: regions,
      density: spec.density,
      palette: palette,
      trayCapacity: tray,
      par: par,
      moveLimit: par + slack,
      layout: layout,
      stones: stones,
      tier: tier,
      collectible: collectibles[id],
    );
  }

  static Palette _palette(int id, LevelTier tier, int regions) {
    if (tier == LevelTier.hard) {
      const mono = [Palette.sapphire, Palette.rose, Palette.emerald, Palette.topaz];
      return mono[(id ~/ 10) % mono.length];
    }
    return regions <= 4 ? Palette.classic : Palette.rainbow;
  }
}

class _Spec {
  const _Spec(this.shape, this.regions, this.density, this.share);
  final ShapeKind shape;
  final int regions;
  final int density;
  final double share;
}

/// Mulberry32: tiny, fast, and identical on every platform and Dart
/// version (dart:math Random makes no such promise).
class _Rng {
  _Rng(int seed) : _s = seed & 0xFFFFFFFF;
  int _s;

  int _next() {
    _s = (_s + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _s;
    t = _imul(t ^ (t >> 15), t | 1);
    t ^= (t + _imul(t ^ (t >> 7), t | 61)) & 0xFFFFFFFF;
    return (t ^ (t >> 14)) & 0xFFFFFFFF;
  }

  static int _imul(int a, int b) => (a * b) & 0xFFFFFFFF;

  int nextInt(int max) => _next() % max;

  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }
}
