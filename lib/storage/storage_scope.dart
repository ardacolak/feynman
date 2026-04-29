import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:ogrenme_ui_clone/features/auth/application/storage_user_session.dart';

class StorageScope {
  const StorageScope({
    required this.storageUserId,
    required this.safeStorageUserId,
    required this.databasePath,
    required this.legacyDatabasePath,
    required this.prefsPrefix,
  });

  final String storageUserId;
  final String safeStorageUserId;
  final String databasePath;
  final String legacyDatabasePath;
  final String prefsPrefix;

  static String prefsPrefixForStorageUserId(String storageUserId) {
    return 'user.$storageUserId.';
  }

  static Future<StorageScope> resolve({
    String? storageUserId,
  }) async {
    final resolvedStorageUserId = storageUserId ??
        await StorageUserSession.instance.currentStorageUserId();
    final safeStorageUserId = toSafeStorageUserId(resolvedStorageUserId);
    final baseDir = await _resolveBaseDirectory();
    final scopedDir =
        Directory(p.join(baseDir.path, 'user_data', safeStorageUserId));
    await scopedDir.create(recursive: true);

    return StorageScope(
      storageUserId: resolvedStorageUserId,
      safeStorageUserId: safeStorageUserId,
      databasePath: p.join(scopedDir.path, 'feynman_ai.sqlite'),
      legacyDatabasePath: p.join(baseDir.path, 'feynman_ai.sqlite'),
      prefsPrefix: prefsPrefixForStorageUserId(resolvedStorageUserId),
    );
  }

  static String toSafeStorageUserId(String storageUserId) {
    final normalized = storageUserId
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (normalized.isNotEmpty) return normalized;
    return 'anonymous_storage_user';
  }

  static Future<Directory> _resolveBaseDirectory() async {
    try {
      final Directory baseDir;
      if (Platform.isAndroid || Platform.isIOS) {
        baseDir = await getApplicationDocumentsDirectory();
      } else {
        baseDir = await getApplicationSupportDirectory();
      }
      await baseDir.create(recursive: true);
      return baseDir;
    } catch (_) {
      final fallbackDir =
          Directory(p.join(Directory.systemTemp.path, 'feynman_ai'));
      await fallbackDir.create(recursive: true);
      return fallbackDir;
    }
  }
}
