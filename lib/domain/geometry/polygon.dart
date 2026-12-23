import 'dart:math' as math;

import 'vec2.dart';

/// Simple polygon (closed implicitly, any winding). Pure maths, no rendering.
class Polygon {
  Polygon(List<Vec2> points) : points = List.unmodifiable(points);

  final List<Vec2> points;

  /// Signed area by the shoelace formula (> 0 for counter-clockwise in a
  /// y-up frame; our board frame is y-down, so the sign flips — we only
  /// ever use the absolute value).
  double get signedArea {
    var a = 0.0;
    for (var i = 0; i < points.length; i++) {
      a += points[i].cross(points[(i + 1) % points.length]);
    }
    return a / 2;
  }

  double get area => signedArea.abs();

  /// Area-weighted centroid (falls back to the vertex mean when degenerate).
  Vec2 get centroid {
    final a = signedArea;
    if (a.abs() < 1e-12) {
      return points.fold<Vec2>(Vec2.zero, (s, p) => s + p) / points.length.toDouble();
    }
    var cx = 0.0, cy = 0.0;
    for (var i = 0; i < points.length; i++) {
      final p = points[i], q = points[(i + 1) % points.length];
      final f = p.cross(q);
      cx += (p.x + q.x) * f;
      cy += (p.y + q.y) * f;
    }
    return Vec2(cx / (6 * a), cy / (6 * a));
  }

  ({double left, double top, double right, double bottom}) get bounds {
    var l = double.infinity, t = double.infinity;
    var r = -double.infinity, b = -double.infinity;
    for (final p in points) {
      l = math.min(l, p.x);
      t = math.min(t, p.y);
      r = math.max(r, p.x);
      b = math.max(b, p.y);
    }
    return (left: l, top: t, right: r, bottom: b);
  }

  /// Even-odd ray casting. Works for concave polygons.
  bool contains(Vec2 p) {
    var inside = false;
    for (var i = 0, j = points.length - 1; i < points.length; j = i++) {
      final a = points[i], b = points[j];
      if ((a.y > p.y) != (b.y > p.y) &&
          p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) {
        inside = !inside;
      }
    }
    return inside;
  }

  /// Shortest distance from [p] to the polygon boundary.
  double distanceToEdge(Vec2 p) {
    var best = double.infinity;
    for (var i = 0; i < points.length; i++) {
      best = math.min(
        best,
        segmentDistance(p, points[i], points[(i + 1) % points.length]),
      );
    }
    return best;
  }

  /// Clips this polygon to the half-plane `dot(n, p) <= c`
  /// (one Sutherland–Hodgman pass). Repeated passes clip to any convex
  /// window, which is all the board shapes need (stripes, slabs).
  Polygon clipHalfPlane(Vec2 n, double c) {
    final out = <Vec2>[];
    for (var i = 0; i < points.length; i++) {
      final cur = points[i], nxt = points[(i + 1) % points.length];
      final dc = n.dot(cur) - c, dn = n.dot(nxt) - c;
      if (dc <= 0) out.add(cur);
      if ((dc <= 0) != (dn <= 0)) {
        out.add(cur.lerp(nxt, dc / (dc - dn)));
      }
    }
    return Polygon(out);
  }

  /// Keeps the part with `xMin <= x <= xMax`.
  Polygon clipVerticalSlab(double xMin, double xMax) => clipHalfPlane(
    const Vec2(-1, 0),
    -xMin,
  ).clipHalfPlane(const Vec2(1, 0), xMax);

  Polygon map(Vec2 Function(Vec2) f) => Polygon(points.map(f).toList());

  static double segmentDistance(Vec2 p, Vec2 a, Vec2 b) {
    final ab = b - a;
    final len2 = ab.dot(ab);
    final t = len2 == 0 ? 0.0 : ((p - a).dot(ab) / len2).clamp(0.0, 1.0);
    return p.distanceTo(a + ab * t);
  }
}
