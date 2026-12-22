// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:jewel_pop/domain/levels/level_def.dart';
import 'package:jewel_pop/domain/levels/level_validator.dart';

/// Usage: dart run tool/validate_levels.dart
/// Exits non-zero if any level in assets/levels/ is invalid or unsolvable.
void main() {
  final files = Directory('assets/levels')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  var failures = 0;
  for (final f in files) {
    final level = LevelDef.fromJson(
      jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
    );
    final errors = const LevelValidator().validate(level);
    if (errors.isEmpty) {
      print('OK   ${f.path}');
    } else {
      failures++;
      print('FAIL ${f.path}\n  - ${errors.join('\n  - ')}');
    }
  }
  print('${files.length - failures}/${files.length} levels valid');
  if (failures > 0) exit(1);
}
