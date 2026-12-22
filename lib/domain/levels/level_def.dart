import '../puzzle/gem.dart';

/// Static, deterministic level definition loaded from JSON.
class LevelDef {
  const LevelDef({
    required this.id,
    required this.columns,
    required this.rows,
    required this.par,
    required this.trayCapacity,
    required this.gems,
    this.stones = const [],
    this.matchSize = 3,
  });

  final int id;
  final int columns;
  final int rows;

  /// Target move count used for the star rating.
  final int par;
  final int trayCapacity;

  /// Gems of one color needed in the tray to pop.
  final int matchSize;
  final List<Gem> gems;
  final List<Stone> stones;

  factory LevelDef.fromJson(Map<String, dynamic> json) => LevelDef(
    id: json['id'] as int,
    columns: json['columns'] as int,
    rows: json['rows'] as int,
    par: json['par'] as int,
    trayCapacity: json['trayCapacity'] as int,
    matchSize: json['matchSize'] as int? ?? 3,
    gems: (json['gems'] as List<dynamic>)
        .map((e) => Gem.fromJson(e as Map<String, dynamic>))
        .toList(),
    stones: (json['stones'] as List<dynamic>? ?? const [])
        .map((e) => Stone.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'columns': columns,
    'rows': rows,
    'par': par,
    'trayCapacity': trayCapacity,
    'matchSize': matchSize,
    'gems': gems.map((g) => g.toJson()).toList(),
    'stones': stones.map((s) => s.toJson()).toList(),
  };
}
