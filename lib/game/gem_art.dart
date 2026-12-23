import 'dart:math' as math;
import 'dart:ui';

/// Pre-renders one gem image per color (and colorblind symbol) at load
/// time. Components then draw a single image per frame: no paths, gradients
/// or Paint allocations in render().
class GemArt {
  GemArt._(this.images);

  static const resolution = 128;

  /// Image per color index.
  final List<Image> images;

  static GemArt build(List<Color> colors, {required bool symbols, required bool monochrome}) {
    return GemArt._([
      for (var i = 0; i < colors.length; i++)
        _render(colors[i], symbols ? i : null, monochrome: monochrome),
    ]);
  }

  static Image _render(Color color, int? symbol, {required bool monochrome}) {
    final s = resolution.toDouble();
    final c = Offset(s / 2, s / 2);
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);

    // Drop shadow.
    canvas.drawCircle(
      c + Offset(0, s * 0.04),
      s * 0.46,
      Paint()
        ..color = const Color(0x55000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    // Rim: white on single-hue boards so gems pop off same-color regions.
    canvas.drawCircle(
      c,
      s * 0.46,
      Paint()..color = monochrome ? const Color(0xFFF4F2FF) : _shade(color, 0.35),
    );
    // Body.
    canvas.drawCircle(
      c,
      s * 0.40,
      Paint()
        ..shader = Gradient.radial(
          c - Offset(s * 0.12, s * 0.14),
          s * 0.5,
          [_tint(color, 0.35), color, _shade(color, 0.3)],
          [0, 0.55, 1],
        ),
    );
    // Facet: a rhombus with a lighter top half, like the Figma gems.
    final r = s * 0.2;
    final top = c - Offset(0, r);
    final right = c + Offset(r, 0);
    final bottom = c + Offset(0, r);
    final left = c - Offset(r, 0);
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(right.dx, right.dy)
        ..lineTo(bottom.dx, bottom.dy)
        ..lineTo(left.dx, left.dy)
        ..close(),
      Paint()..color = _shade(color, 0.12),
    );
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(right.dx, right.dy)
        ..lineTo(left.dx, left.dy)
        ..close(),
      Paint()..color = _tint(color, 0.45),
    );
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(right.dx, right.dy)
        ..lineTo(bottom.dx, bottom.dy)
        ..lineTo(left.dx, left.dy)
        ..close(),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.03
        ..color = const Color(0xDDFFFFFF),
    );
    // Sparkle.
    _sparkle(canvas, c + Offset(-s * 0.2, -s * 0.2), s * 0.07);

    if (symbol != null) _symbol(canvas, symbol, c + Offset(s * 0.2, s * 0.2), s * 0.11);

    final picture = recorder.endRecording();
    final image = picture.toImageSync(resolution, resolution);
    picture.dispose();
    return image;
  }

  static void _sparkle(Canvas canvas, Offset p, double r) {
    final paint = Paint()..color = const Color(0xEEFFFFFF);
    final path = Path()
      ..moveTo(p.dx, p.dy - r)
      ..quadraticBezierTo(p.dx, p.dy, p.dx + r, p.dy)
      ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + r)
      ..quadraticBezierTo(p.dx, p.dy, p.dx - r, p.dy)
      ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  /// Colorblind symbols: circle, triangle, square, diamond, star, plus.
  static void _symbol(Canvas canvas, int i, Offset p, double r) {
    canvas.drawCircle(p, r * 1.45, Paint()..color = const Color(0xFF15122B));
    final paint = Paint()..color = const Color(0xFFFFFFFF);
    switch (i % 6) {
      case 0:
        canvas.drawCircle(p, r * 0.8, paint);
      case 1:
        canvas.drawPath(
          Path()
            ..moveTo(p.dx, p.dy - r)
            ..lineTo(p.dx + r, p.dy + r * 0.8)
            ..lineTo(p.dx - r, p.dy + r * 0.8)
            ..close(),
          paint,
        );
      case 2:
        canvas.drawRect(Rect.fromCenter(center: p, width: r * 1.5, height: r * 1.5), paint);
      case 3:
        canvas.drawPath(
          Path()
            ..moveTo(p.dx, p.dy - r)
            ..lineTo(p.dx + r, p.dy)
            ..lineTo(p.dx, p.dy + r)
            ..lineTo(p.dx - r, p.dy)
            ..close(),
          paint,
        );
      case 4:
        final path = Path();
        for (var k = 0; k < 10; k++) {
          final a = -math.pi / 2 + k * math.pi / 5;
          final rr = k.isEven ? r * 1.05 : r * 0.45;
          final q = p + Offset(math.cos(a) * rr, math.sin(a) * rr);
          k == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
        }
        canvas.drawPath(path..close(), paint);
      default:
        canvas
          ..drawRect(Rect.fromCenter(center: p, width: r * 1.8, height: r * 0.55), paint)
          ..drawRect(Rect.fromCenter(center: p, width: r * 0.55, height: r * 1.8), paint);
    }
  }

  static Color _tint(Color c, double t) => Color.lerp(c, const Color(0xFFFFFFFF), t)!;
  static Color _shade(Color c, double t) => Color.lerp(c, const Color(0xFF000000), t)!;

  void dispose() {
    for (final i in images) {
      i.dispose();
    }
  }
}
