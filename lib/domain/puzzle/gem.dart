import 'gem_color.dart';

/// A gem sitting on a board cell. Immutable.
class Gem {
  const Gem({
    required this.id,
    required this.color,
    required this.col,
    required this.row,
    this.stoneId,
  });

  final int id;
  final GemColor color;
  final int col;
  final int row;

  /// When set, the gem is locked until this stone is broken.
  final String? stoneId;

  factory Gem.fromJson(Map<String, dynamic> json) => Gem(
    id: json['id'] as int,
    color: GemColor.parse(json['color'] as String),
    col: json['col'] as int,
    row: json['row'] as int,
    stoneId: json['stone'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'color': color.name,
    'col': col,
    'row': row,
    if (stoneId != null) 'stone': stoneId,
  };
}

/// A stone slab covering a rectangle of cells. Broken by the hammer booster.
class Stone {
  const Stone({
    required this.id,
    required this.col,
    required this.row,
    required this.cols,
    required this.rows,
  });

  final String id;
  final int col;
  final int row;
  final int cols;
  final int rows;

  bool covers(int c, int r) =>
      c >= col && c < col + cols && r >= row && r < row + rows;

  factory Stone.fromJson(Map<String, dynamic> json) => Stone(
    id: json['id'] as String,
    col: json['col'] as int,
    row: json['row'] as int,
    cols: json['cols'] as int,
    rows: json['rows'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'col': col,
    'row': row,
    'cols': cols,
    'rows': rows,
  };
}
