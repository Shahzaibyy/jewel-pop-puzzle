import 'dart:math' as math;

/// Immutable 2D vector used by the pure-Dart geometry and rules code.
/// (Flame's Vector2 is mutable and lives in the rendering layer.)
class Vec2 {
  const Vec2(this.x, this.y);

  static const zero = Vec2(0, 0);

  final double x;
  final double y;

  Vec2 operator +(Vec2 o) => Vec2(x + o.x, y + o.y);
  Vec2 operator -(Vec2 o) => Vec2(x - o.x, y - o.y);
  Vec2 operator *(double s) => Vec2(x * s, y * s);
  Vec2 operator /(double s) => Vec2(x / s, y / s);

  double dot(Vec2 o) => x * o.x + y * o.y;

  /// z-component of the 3D cross product; > 0 when [o] is counter-clockwise.
  double cross(Vec2 o) => x * o.y - y * o.x;

  double get length => math.sqrt(x * x + y * y);
  double distanceTo(Vec2 o) => (this - o).length;

  Vec2 lerp(Vec2 o, double t) => Vec2(x + (o.x - x) * t, y + (o.y - y) * t);

  @override
  bool operator ==(Object other) =>
      other is Vec2 && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() =>
      'Vec2(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)})';
}
