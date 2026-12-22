import 'dart:convert';

import '../../core/logging/app_logger.dart';
import '../models/game_settings.dart';
import '../models/player_progress.dart';
import '../storage/key_value_store.dart';

/// Loads and saves player progress and settings. Corrupt or unknown data
/// never crashes the game: it falls back to defaults and logs.
class ProgressRepository {
  ProgressRepository(this._store);

  static const progressKey = 'player_progress';
  static const settingsKey = 'game_settings';

  final KeyValueStore _store;

  Future<PlayerProgress> loadProgress() async {
    final raw = await _store.read(progressKey);
    if (raw == null) return const PlayerProgress();
    try {
      return PlayerProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object catch (e) {
      AppLogger.warn('Progress unreadable, using defaults', e);
      return const PlayerProgress();
    }
  }

  Future<void> saveProgress(PlayerProgress progress) =>
      _store.write(progressKey, jsonEncode(progress.toJson()));

  Future<GameSettings> loadSettings() async {
    final raw = await _store.read(settingsKey);
    if (raw == null) return const GameSettings();
    try {
      return GameSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object catch (e) {
      AppLogger.warn('Settings unreadable, using defaults', e);
      return const GameSettings();
    }
  }

  Future<void> saveSettings(GameSettings settings) =>
      _store.write(settingsKey, jsonEncode(settings.toJson()));
}
