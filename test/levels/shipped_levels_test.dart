import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/core/constants/game_constants.dart';
import 'package:jewel_pop/data/repositories/level_repository.dart';
import 'package:jewel_pop/domain/levels/level_def.dart';
import 'package:jewel_pop/domain/levels/level_validator.dart';

import '../helpers/fixtures.dart';

void main() {
  test('level files match GameConstants.levelCount', () {
    for (var id = 1; id <= GameConstants.levelCount; id++) {
      expect(File(LevelRepository.assetPath(id)).existsSync(), isTrue, reason: 'missing level $id');
    }
    expect(File(LevelRepository.assetPath(GameConstants.levelCount + 1)).existsSync(), isFalse);
  });

  for (var id = 1; id <= GameConstants.levelCount; id++) {
    test('level $id is valid and solvable', () {
      final raw = File(LevelRepository.assetPath(id)).readAsStringSync();
      final level = LevelDef.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      expect(level.id, id);
      expect(const LevelValidator().validate(level), isEmpty);
    });
  }

  test('fixtures are valid', () {
    expect(const LevelValidator().validate(simpleLevel()), isEmpty);
    expect(const LevelValidator().validate(stoneLevel()), isEmpty);
  });

  test('validator catches unbalanced colors', () {
    final level = LevelDef.fromJson(simpleLevel().toJson()..['matchSize'] = 4);
    expect(const LevelValidator().validate(level), isNotEmpty);
  });
}
