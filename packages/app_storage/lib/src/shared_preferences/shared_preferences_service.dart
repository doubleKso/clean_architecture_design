import 'package:shared_preferences/shared_preferences.dart';

/// Wrapper around `SharedPreferences` for simple key-value persistence.
///
/// Intended for non-sensitive settings (flags, small strings).
class SharedPreferencesService {
  SharedPreferencesService(this._sharedPreferences);

  final SharedPreferences _sharedPreferences;

  /// Initialize the service by resolving the underlying instance.
  static Future<SharedPreferencesService> create() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    return SharedPreferencesService(sharedPreferences);
  }

  /// Persist a string value.
  Future<bool> setString(String key, String value) {
    return _sharedPreferences.setString(key, value);
  }

  /// Read a string value, or null if not present.
  String? getString(String key) {
    return _sharedPreferences.getString(key);
  }

  /// Persist a boolean value.
  Future<bool> setBool(String key, bool value) {
    return _sharedPreferences.setBool(key, value);
  }

  /// Read a boolean value, or null if not present.
  bool? getBool(String key) {
    return _sharedPreferences.getBool(key);
  }

  /// Remove a single key.
  Future<bool> remove(String key) {
    return _sharedPreferences.remove(key);
  }

  /// Clear all stored values for this preferences instance.
  Future<bool> clear() {
    return _sharedPreferences.clear();
  }
}
