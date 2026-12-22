/// Gem colors. Enum names are the JSON keys used in level files.
enum GemColor {
  red,
  blue,
  green,
  yellow,
  purple,
  orange;

  static GemColor parse(String value) => GemColor.values.firstWhere(
    (c) => c.name == value,
    orElse: () => throw FormatException('Unknown gem color "$value"'),
  );
}
