/// Color sets used by levels. Region i is painted with color i of the
/// palette. The actual ARGB values live in the theme (presentation), the
/// domain only knows which set a level uses.
///
/// [classic] and [rainbow] use clearly different hues. The single-hue
/// palettes are the "hard" tiers from the design: five shades of one hue,
/// so the challenge is telling them apart.
enum Palette {
  classic,
  rainbow,
  sapphire,
  rose,
  emerald,
  topaz;

  bool get isMonochrome => index >= Palette.sapphire.index;

  /// Number of distinct colors the palette offers.
  int get size => this == Palette.classic ? 4 : 6;

  static Palette parse(String value) => Palette.values.firstWhere(
    (p) => p.name == value,
    orElse: () => throw FormatException('Unknown palette "$value"'),
  );
}
