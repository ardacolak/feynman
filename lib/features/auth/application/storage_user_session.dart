import 'dart:async';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/features/auth/application/auth_service.dart';

class StorageUserSnapshot {
  const StorageUserSnapshot({
    required this.currentStorageUserId,
    required this.firebaseUid,
    required this.isAnonymous,
    required this.isSignedIn,
    required this.migrationRequired,
    required this.guestLocalFallbackId,
  });

  final String currentStorageUserId;
  final String? firebaseUid;
  final bool isAnonymous;
  final bool isSignedIn;
  final bool migrationRequired;
  final String guestLocalFallbackId;
}

class StorageUserSession {
  StorageUserSession({
    SharedPreferences? preferences,
    AuthService? authService,
    String Function()? localIdFactory,
    String? Function()? firebaseUidResolver,
    bool Function()? anonymousResolver,
    Stream<User?> Function()? authStateStreamFactory,
  })  : _prefs = preferences,
        _authService = authService ?? AuthService.instance,
        _localIdFactory = localIdFactory ?? _defaultLocalIdFactory,
        _firebaseUidResolver = firebaseUidResolver,
        _anonymousResolver = anonymousResolver,
        _authStateStreamFactory = authStateStreamFactory;

  static final StorageUserSession instance = StorageUserSession();

  static const String _fallbackIdKey = 'storage_user.fallback_local_id';
  static const String _lastStorageUserIdKey =
      'storage_user.last_resolved_storage_user_id';

  SharedPreferences? _prefs;
  final AuthService _authService;
  final String Function() _localIdFactory;
  final String? Function()? _firebaseUidResolver;
  final bool Function()? _anonymousResolver;
  final Stream<User?> Function()? _authStateStreamFactory;

  Future<StorageUserSnapshot> snapshot() async {
    await _ensurePrefs();
    final fallbackId = _prefs!.getString(_fallbackIdKey) ?? _localIdFactory();
    if (!_prefs!.containsKey(_fallbackIdKey)) {
      await _prefs!.setString(_fallbackIdKey, fallbackId);
    }

    final firebaseUid =
        _firebaseUidResolver?.call() ?? _authService.currentFirebaseUser?.uid;
    final isAnonymous = _anonymousResolver?.call() ??
        (_authService.currentFirebaseUser?.isAnonymous ?? false);
    final currentStorageUserId = firebaseUid ?? fallbackId;
    final previousStorageUserId = _prefs!.getString(_lastStorageUserIdKey);
    final migrationRequired = previousStorageUserId != null &&
        previousStorageUserId.isNotEmpty &&
        previousStorageUserId != currentStorageUserId;

    await _prefs!.setString(_lastStorageUserIdKey, currentStorageUserId);

    return StorageUserSnapshot(
      currentStorageUserId: currentStorageUserId,
      firebaseUid: firebaseUid,
      isAnonymous: isAnonymous,
      isSignedIn: firebaseUid != null && !isAnonymous,
      migrationRequired: migrationRequired,
      guestLocalFallbackId: fallbackId,
    );
  }

  Future<String> currentStorageUserId() async {
    final resolved = await snapshot();
    return resolved.currentStorageUserId;
  }

  Future<String> guestLocalFallbackId() async {
    final resolved = await snapshot();
    return resolved.guestLocalFallbackId;
  }

  Stream<StorageUserSnapshot> storageStateChanges() async* {
    yield await snapshot();
    final stream =
        _authStateStreamFactory?.call() ?? _authService.rawAuthStateChanges();
    await for (final _ in stream) {
      yield await snapshot();
    }
  }

  Future<void> resetForTesting() async {
    _prefs = null;
  }

  Future<void> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static String _defaultLocalIdFactory() {
    final random = Random.secure();
    String nextHex(int length) {
      final buffer = StringBuffer();
      for (var index = 0; index < length; index++) {
        buffer.write(random.nextInt(16).toRadixString(16));
      }
      return buffer.toString();
    }

    return 'local_${nextHex(8)}_${nextHex(4)}_${nextHex(4)}_${nextHex(12)}';
  }
}
