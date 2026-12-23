import 'dart:math' as math;

import 'polygon.dart';
import 'vec2.dart';

/// Board silhouettes from the design: quadrant box, striped columns, heart,
/// star, diamond and the pixel-art shapes (fox, crown, butterfly).
enum ShapeKind { quads, stripes, heart, star, diamond, fox, crown, butterfly }

/// One colored region of the board. Region index == the gem color that
/// belongs there.
class BoardRegion {
  BoardRegion({required this.outline, required List<int> slots})
    : slots = List.unmodifiable(slots);

  /// Region boundary for polygon shapes. Empty for pixel shapes.
  final Polygon? outline;

  /// Slot indices inside this region.
  final List<int> slots;
}

/// Pixel-art layout: a cols x rows grid, each filled cell is one slot.
class PixelGrid {
  PixelGrid({required this.cols, required this.rows, required List<int> cellRegion})
    : cellRegion = List.unmodifiable(cellRegion);

  final int cols;
  final int rows;

  /// Region per cell (row-major), -1 when the cell is outside the shape.
  final List<int> cellRegion;

  int regionAt(int c, int r) =>
      c < 0 || r < 0 || c >= cols || r >= rows ? -1 : cellRegion[r * cols + c];
}

/// Resolved board geometry in a unit frame: x in [0, 1], y in [0, height].
/// The rendering layer only scales and translates it.
class BoardGeometry {
  BoardGeometry({
    required this.kind,
    required this.height,
    required List<BoardRegion> regions,
    required List<Vec2> slotPositions,
    required List<int> slotRegion,
    required this.gemRadius,
    this.pixels,
    this.silhouette,
  }) : regions = List.unmodifiable(regions),
       slotPositions = List.unmodifiable(slotPositions),
       slotRegion = List.unmodifiable(slotRegion);

  final ShapeKind kind;
  final double height;
  final List<BoardRegion> regions;
  final List<Vec2> slotPositions;
  final List<int> slotRegion;
  final double gemRadius;
  final PixelGrid? pixels;

  /// Outer outline for polygon shapes (used for the gold frame).
  final Polygon? silhouette;

  int get slotCount => slotPositions.length;
  int get regionCount => regions.length;
}

/// Builds [BoardGeometry] deterministically from a shape and a size.
///
/// [regions] is the number of colors; [density] is the lattice resolution
/// (roughly gems per row). Both are clamped to what the shape supports.
abstract final class BoardShapes {
  static BoardGeometry build(ShapeKind kind, {required int regions, required int density}) {
    return switch (kind) {
      ShapeKind.quads => _quads(density.clamp(2, 6)),
      ShapeKind.stripes => _stripes(regions.clamp(3, 6), density.clamp(4, 10)),
      ShapeKind.heart => _heart(regions.clamp(3, 6), density),
      ShapeKind.star => _star(density),
      ShapeKind.diamond => _diamond(density),
      ShapeKind.fox => _pixels(kind, _foxMask, regions.clamp(3, 6)),
      ShapeKind.crown => _pixels(kind, _crownMask, regions.clamp(3, 6)),
      ShapeKind.butterfly => _pixels(kind, _butterflyMask, regions.clamp(3, 6)),
    };
  }

  /// Regions each shape always has (others are set by the level).
  static int fixedRegions(ShapeKind kind) => switch (kind) {
    ShapeKind.quads => 4,
    ShapeKind.star || ShapeKind.diamond => 5,
    _ => 0,
  };

  // ---------------------------------------------------------------- quads

  static BoardGeometry _quads(int perSide) {
    final rects = [
      _rect(0, 0, .5, .5),
      _rect(.5, 0, 1, .5),
      _rect(0, .5, .5, 1),
      _rect(.5, .5, 1, 1),
    ];
    final h = 1 / (perSide * 2);
    return _fromPolygons(
      ShapeKind.quads,
      rects,
      height: 1,
      lattice: _squareLattice(h, 1, 1),
      spacing: h,
      inset: 0.3,
      silhouette: _rect(0, 0, 1, 1),
    );
  }

  // -------------------------------------------------------------- stripes

  static BoardGeometry _stripes(int k, int rows) {
    final w = 1 / k;
    final height = rows * w;
    final polys = [for (var i = 0; i < k; i++) _rect(i * w, 0, (i + 1) * w, height)];
    return _fromPolygons(
      ShapeKind.stripes,
      polys,
      height: height,
      lattice: _squareLattice(w, 1, height),
      spacing: w,
      inset: 0.3,
      silhouette: _rect(0, 0, 1, height),
    );
  }

  // ---------------------------------------------------------------- heart

  /// Classic parametric heart: x = 16 sin^3 t,
  /// y = 13 cos t - 5 cos 2t - 2 cos 3t - cos 4t, normalized into the
  /// unit frame and cut into vertical stripes, one per color.
  static BoardGeometry _heart(int k, int density) {
    const n = 160;
    final raw = <Vec2>[
      for (var i = 0; i < n; i++)
        () {
          final t = 2 * math.pi * i / n;
          final s = math.sin(t);
          return Vec2(
            16 * s * s * s,
            -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)),
          );
        }(),
    ];
    final heart = _normalize(Polygon(raw));
    final hgt = heart.bounds.bottom;
    final w = 1 / k;
    final stripes = [
      for (var i = 0; i < k; i++) heart.clipVerticalSlab(i * w, (i + 1) * w),
    ];
    // Columns per stripe so gems line up in vertical lanes like the design.
    final perStripe = math.max(1, (density / k).round());
    final h = w / perStripe;
    return _fromPolygons(
      ShapeKind.heart,
      stripes,
      height: hgt,
      lattice: _squareLattice(h, 1, hgt, dy: h * 0.92),
      spacing: h,
      inset: 0.42,
      silhouette: heart,
    );
  }

  // ----------------------------------------------------------------- star

  static BoardGeometry _star(int density) {
    const c = Vec2(.5, .53);
    const outer = .5;
    const inner = .21;
    Vec2 at(double r, double angle) =>
        Vec2(c.x + r * math.cos(angle), c.y + r * math.sin(angle));
    final tips = [for (var i = 0; i < 5; i++) at(outer, -math.pi / 2 + i * 2 * math.pi / 5)];
    final dents = [
      for (var i = 0; i < 5; i++) at(inner, -math.pi / 2 + math.pi / 5 + i * 2 * math.pi / 5),
    ];
    final kites = [
      for (var i = 0; i < 5; i++) Polygon([c, dents[(i + 4) % 5], tips[i], dents[i]]),
    ];
    final outline = Polygon([
      for (var i = 0; i < 5; i++) ...[tips[i], dents[i]],
    ]);
    final norm = _normalizeAll(kites, outline);
    final h = 1 / density.clamp(7, 14);
    return _fromPolygons(
      ShapeKind.star,
      norm.parts,
      height: norm.height,
      lattice: _hexLattice(h, 1, norm.height),
      spacing: h,
      inset: 0.4,
      silhouette: norm.outline,
    );
  }

  // -------------------------------------------------------------- diamond

  static BoardGeometry _diamond(int density) {
    const tl = Vec2(.24, 0), tr = Vec2(.76, 0);
    const gl = Vec2(0, .32), gr = Vec2(1, .32);
    const culet = Vec2(.5, 1);
    const t1 = Vec2(.41, 0), t2 = Vec2(.59, 0);
    const g1 = Vec2(.33, .32), g2 = Vec2(.67, .32), gm = Vec2(.5, .32);
    final parts = [
      Polygon([tl, t1, g1, gl]),
      Polygon([t1, t2, g2, g1]),
      Polygon([t2, tr, gr, g2]),
      Polygon([gl, gm, culet]),
      Polygon([gm, gr, culet]),
    ];
    final outline = Polygon([tl, tr, gr, culet, gl]);
    final norm = _normalizeAll(parts, outline);
    final h = 1 / density.clamp(7, 14);
    return _fromPolygons(
      ShapeKind.diamond,
      norm.parts,
      height: norm.height,
      lattice: _hexLattice(h, 1, norm.height),
      spacing: h,
      inset: 0.4,
      silhouette: norm.outline,
    );
  }

  // --------------------------------------------------------------- pixels

  static const _foxMask = [
    'XX.........XX',
    'XXX.......XXX',
    'XXXX.....XXXX',
    'XXXXXXXXXXXXX',
    'XXXXXXXXXXXXX',
    'XXXXXXXXXXXXX',
    'XXXXXXXXXXXXX',
    '.XXXXXXXXXXX.',
    '..XXXXXXXXX..',
    '...XXXXXXX...',
    '....XXXXX....',
    '.....XXX.....',
  ];

  static const _crownMask = [
    'X.....X.....X',
    'XX...XXX...XX',
    'XXX.XXXXX.XXX',
    'XXXXXXXXXXXXX',
    'XXXXXXXXXXXXX',
    'XXXXXXXXXXXXX',
    '.XXXXXXXXXXX.',
    '.XXXXXXXXXXX.',
  ];

  static const _butterflyMask = [
    'XXX.......XXX',
    'XXXX.....XXXX',
    'XXXXX...XXXXX',
    'XXXXXX.XXXXXX',
    '.XXXXXXXXXXX.',
    '..XXXXXXXXX..',
    '..XXXXXXXXX..',
    '.XXXXX.XXXXX.',
    'XXXXX...XXXXX',
    'XXXX.....XXXX',
    '.XX.......XX.',
  ];

  /// Splits a pixel mask into [k] compact regions with Lloyd's algorithm
  /// (k-means on cell centers), seeded on an ellipse so it is deterministic.
  static BoardGeometry _pixels(ShapeKind kind, List<String> mask, int k) {
    final rows = mask.length, cols = mask.first.length;
    final cells = <(int, int)>[
      for (var r = 0; r < rows; r++)
        for (var c = 0; c < cols; c++)
          if (mask[r][c] == 'X') (c, r),
    ];
    var cx = 0.0, cy = 0.0;
    for (final (c, r) in cells) {
      cx += c;
      cy += r;
    }
    cx /= cells.length;
    cy /= cells.length;
    var seeds = [
      for (var i = 0; i < k; i++)
        Vec2(
          cx + cols * 0.3 * math.cos(-math.pi / 2 + 2 * math.pi * i / k),
          cy + rows * 0.3 * math.sin(-math.pi / 2 + 2 * math.pi * i / k),
        ),
    ];
    var assign = List<int>.filled(cells.length, 0);
    for (var iter = 0; iter < 12; iter++) {
      assign = [
        for (final (c, r) in cells) _nearest(seeds, Vec2(c.toDouble(), r.toDouble())),
      ];
      final sum = List.filled(k, Vec2.zero);
      final count = List.filled(k, 0);
      for (var i = 0; i < cells.length; i++) {
        sum[assign[i]] += Vec2(cells[i].$1.toDouble(), cells[i].$2.toDouble());
        count[assign[i]]++;
      }
      seeds = [
        for (var j = 0; j < k; j++) count[j] == 0 ? seeds[j] : sum[j] / count[j].toDouble(),
      ];
    }
    final h = 1 / cols;
    final cellRegion = List.filled(rows * cols, -1);
    final positions = <Vec2>[];
    final slotRegion = <int>[];
    final regionSlots = List.generate(k, (_) => <int>[]);
    for (var i = 0; i < cells.length; i++) {
      final (c, r) = cells[i];
      cellRegion[r * cols + c] = assign[i];
      regionSlots[assign[i]].add(positions.length);
      slotRegion.add(assign[i]);
      positions.add(Vec2((c + .5) * h, (r + .5) * h));
    }
    return BoardGeometry(
      kind: kind,
      height: rows * h,
      regions: [for (final s in regionSlots) BoardRegion(outline: null, slots: s)],
      slotPositions: positions,
      slotRegion: slotRegion,
      gemRadius: h * 0.4,
      pixels: PixelGrid(cols: cols, rows: rows, cellRegion: cellRegion),
    );
  }

  static int _nearest(List<Vec2> seeds, Vec2 p) {
    var best = 0;
    var bestD = double.infinity;
    for (var i = 0; i < seeds.length; i++) {
      final d = (seeds[i] - p).dot(seeds[i] - p);
      if (d < bestD) {
        bestD = d;
        best = i;
      }
    }
    return best;
  }

  // -------------------------------------------------------------- helpers

  /// Keeps lattice points that sit inside a region at least
  /// `inset * spacing` away from its edges, so gems never cross a border.
  static BoardGeometry _fromPolygons(
    ShapeKind kind,
    List<Polygon> parts, {
    required double height,
    required List<Vec2> lattice,
    required double spacing,
    required double inset,
    required Polygon silhouette,
  }) {
    final positions = <Vec2>[];
    final slotRegion = <int>[];
    final regionSlots = List.generate(parts.length, (_) => <int>[]);
    final minEdge = spacing * inset;
    for (final p in lattice) {
      for (var r = 0; r < parts.length; r++) {
        if (parts[r].contains(p) && parts[r].distanceToEdge(p) >= minEdge) {
          regionSlots[r].add(positions.length);
          slotRegion.add(r);
          positions.add(p);
          break;
        }
      }
    }
    return BoardGeometry(
      kind: kind,
      height: height,
      regions: [
        for (var r = 0; r < parts.length; r++)
          BoardRegion(outline: parts[r], slots: regionSlots[r]),
      ],
      slotPositions: positions,
      slotRegion: slotRegion,
      gemRadius: spacing * 0.4,
      silhouette: silhouette,
    );
  }

  static List<Vec2> _squareLattice(double h, double width, double height, {double? dy}) {
    final stepY = dy ?? h;
    return [
      for (var y = stepY / 2; y < height; y += stepY)
        for (var x = h / 2; x < width; x += h) Vec2(x, y),
    ];
  }

  /// Hexagonal packing: rows sqrt(3)/2 apart, odd rows shifted half a step.
  static List<Vec2> _hexLattice(double h, double width, double height) {
    final dy = h * math.sqrt(3) / 2;
    final out = <Vec2>[];
    var row = 0;
    for (var y = dy / 2; y < height; y += dy, row++) {
      final offset = row.isOdd ? h : h / 2;
      for (var x = offset; x < width; x += h) {
        out.add(Vec2(x, y));
      }
    }
    return out;
  }

  static Polygon _rect(double l, double t, double r, double b) =>
      Polygon([Vec2(l, t), Vec2(r, t), Vec2(r, b), Vec2(l, b)]);

  /// Scales a polygon so its width is 1 and its top-left is the origin.
  static Polygon _normalize(Polygon p) {
    final b = p.bounds;
    final s = 1 / (b.right - b.left);
    return p.map((v) => Vec2((v.x - b.left) * s, (v.y - b.top) * s));
  }

  static ({List<Polygon> parts, Polygon outline, double height}) _normalizeAll(
    List<Polygon> parts,
    Polygon outline,
  ) {
    final b = outline.bounds;
    final s = 1 / (b.right - b.left);
    Vec2 f(Vec2 v) => Vec2((v.x - b.left) * s, (v.y - b.top) * s);
    return (
      parts: [for (final p in parts) p.map(f)],
      outline: outline.map(f),
      height: (b.bottom - b.top) * s,
    );
  }
}
