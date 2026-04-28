import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/storage/storage_scope.dart';

class LocalPersistenceMigrator {
  LocalPersistenceMigrator({
    SharedPreferences? preferences,
  }) : _preferences = preferences;

  static final LocalPersistenceMigrator instance = LocalPersistenceMigrator();

  static const String _dbMigrationPrefix = 'storage.db_migration.';

  SharedPreferences? _preferences;

  Future<bool> claimLegacyDatabase({
    required StorageScope scope,
  }) async {
    return claimDatabase(
      sourceDatabasePath: scope.legacyDatabasePath,
      targetDatabasePath: scope.databasePath,
      successMarkerKey: '$_dbMigrationPrefix${scope.safeStorageUserId}',
    );
  }

  Future<bool> claimDatabase({
    required String sourceDatabasePath,
    required String targetDatabasePath,
    required String successMarkerKey,
  }) async {
    final prefs = await _ensurePrefs();
    if (prefs.getBool(successMarkerKey) ?? false) {
      return false;
    }

    final sourceFile = File(sourceDatabasePath);
    final targetFile = File(targetDatabasePath);

    if (targetFile.existsSync()) {
      await prefs.setBool(successMarkerKey, true);
      return false;
    }
    if (!sourceFile.existsSync()) {
      return false;
    }
    if (sourceFile.path == targetFile.path) {
      await prefs.setBool(successMarkerKey, true);
      return false;
    }

    await targetFile.parent.create(recursive: true);
    if (targetFile.existsSync()) {
      await prefs.setBool(successMarkerKey, true);
      return false;
    }

    try {
      await sourceFile.copy(targetFile.path);
      await prefs.setBool(successMarkerKey, true);
      return true;
    } catch (_) {
      if (targetFile.existsSync()) {
        await targetFile.delete();
      }
      rethrow;
    }
  }

  Future<void> resetForTesting() async {
    _preferences = null;
  }

  Future<SharedPreferences> _ensurePrefs() async {
    _preferences ??= await SharedPreferences.getInstance();
    return _preferences!;
  }
}
