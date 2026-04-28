import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/features/auth/application/storage_user_session.dart';
import 'package:ogrenme_ui_clone/storage/storage_scope.dart';

class UserScopedPreferences {
  UserScopedPreferences._({
    required SharedPreferences preferences,
    required String prefix,
  })  : _preferences = preferences,
        _prefix = prefix;

  final SharedPreferences _preferences;
  final String _prefix;

  static Future<UserScopedPreferences> forCurrentUser({
    SharedPreferences? preferences,
  }) async {
    final prefs = preferences ?? await SharedPreferences.getInstance();
    final storageUserId =
        await StorageUserSession.instance.currentStorageUserId();
    final scope = await StorageScope.resolve(storageUserId: storageUserId);
    return UserScopedPreferences._(
      preferences: prefs,
      prefix: scope.prefsPrefix,
    );
  }

  String scopedKey(String key) => '$_prefix$key';

  Future<String?> getString(String key) async {
    return _readWithLazyMigration<String>(
      key,
      getter: (prefs, rawKey) => prefs.getString(rawKey),
      setter: (prefs, rawKey, value) => prefs.setString(rawKey, value),
    );
  }

  Future<int?> getInt(String key) async {
    return _readWithLazyMigration<int>(
      key,
      getter: (prefs, rawKey) => prefs.getInt(rawKey),
      setter: (prefs, rawKey, value) => prefs.setInt(rawKey, value),
    );
  }

  Future<bool?> getBool(String key) async {
    return _readWithLazyMigration<bool>(
      key,
      getter: (prefs, rawKey) => prefs.getBool(rawKey),
      setter: (prefs, rawKey, value) => prefs.setBool(rawKey, value),
    );
  }

  Future<List<String>?> getStringList(String key) async {
    return _readWithLazyMigration<List<String>>(
      key,
      getter: (prefs, rawKey) => prefs.getStringList(rawKey),
      setter: (prefs, rawKey, value) => prefs.setStringList(rawKey, value),
    );
  }

  Future<bool> setString(String key, String value) {
    return _preferences.setString(scopedKey(key), value);
  }

  Future<bool> setInt(String key, int value) {
    return _preferences.setInt(scopedKey(key), value);
  }

  Future<bool> setBool(String key, bool value) {
    return _preferences.setBool(scopedKey(key), value);
  }

  Future<bool> setStringList(String key, List<String> value) {
    return _preferences.setStringList(scopedKey(key), value);
  }

  Future<bool> remove(String key) {
    return _preferences.remove(scopedKey(key));
  }

  Future<bool> containsKey(String key) async {
    return _preferences.containsKey(scopedKey(key));
  }

  Future<T?> _readWithLazyMigration<T>(
    String key, {
    required T? Function(SharedPreferences prefs, String rawKey) getter,
    required Future<bool> Function(
            SharedPreferences prefs, String rawKey, T value)
        setter,
  }) async {
    final namespacedKey = scopedKey(key);
    final scopedValue = getter(_preferences, namespacedKey);
    if (scopedValue != null) return scopedValue;

    final legacyValue = getter(_preferences, key);
    if (legacyValue == null) return null;
    await setter(_preferences, namespacedKey, legacyValue);
    return legacyValue;
  }
}
