import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/constants/game_constants.dart';
import '../../domain/levels/level_def.dart';

/// Loads bundled level JSON (offline assets) with an in-memory cache.
class LevelRepository {
  LevelRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Map<int, LevelDef> _cache = {};

  int get levelCount => GameConstants.levelCount;

  static String assetPath(int id) =>
      'assets/levels/level_${id.toString().padLeft(3, '0')}.json';

  Future<LevelDef> load(int id) async {
    RangeError.checkValueInInterval(id, 1, levelCount, 'id');
    final cached = _cache[id];
    if (cached != null) return cached;
    final raw = await _bundle.loadString(assetPath(id));
    final level = LevelDef.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return _cache[id] = level;
  }
}
