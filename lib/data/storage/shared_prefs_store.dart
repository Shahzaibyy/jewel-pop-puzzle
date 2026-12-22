import 'package:shared_preferences/shared_preferences.dart';

import 'key_value_store.dart';

/// Production store backed by shared_preferences (local, offline).
class SharedPrefsStore implements KeyValueStore {
  SharedPrefsStore._(this._prefs);

  static Future<SharedPrefsStore> create() async =>
      SharedPrefsStore._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  @override
  Future<String?> read(String key) async => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  Future<void> delete(String key) async {
    await _prefs.remove(key);
  }
}
