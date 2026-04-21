import 'dart:developer' as developer;

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/auth/data/firebase_bootstrap.dart';

class AppCheckInitializer {
  AppCheckInitializer._();

  static const bool _enabled = bool.fromEnvironment(
    'FIREBASE_APP_CHECK_ENABLED',
    defaultValue: false,
  );
  static const String _androidProviderName = String.fromEnvironment(
    'FIREBASE_APP_CHECK_ANDROID_PROVIDER',
    defaultValue: 'debug',
  );
  static const String _debugToken = String.fromEnvironment(
    'FIREBASE_APP_CHECK_DEBUG_TOKEN',
  );

  static Future<void> activateIfConfigured() async {
    if (!_enabled || !FirebaseBootstrap.initialized) return;

    try {
      final provider = _resolveAndroidProvider();
      await FirebaseAppCheck.instance.activate(
        providerAndroid: provider,
      );
      _debugLog(
        'Activated App Check: androidProvider=${provider.type}, '
        'explicitDebugToken=$_usesExplicitDebugToken.',
      );
    } catch (_) {
      // Keep startup resilient while App Check is being rolled out. Enable
      // enforcement in Firebase Console only after debug/provider tokens are
      // verified for every release channel.
      _debugLog('App Check activation failed; startup will continue.');
    }
  }

  static AndroidAppCheckProvider _resolveAndroidProvider() {
    switch (_androidProviderName.trim().toLowerCase()) {
      case 'playintegrity':
      case 'play_integrity':
        return const AndroidPlayIntegrityProvider();
      case 'debug':
      default:
        if (kReleaseMode) {
          return const AndroidPlayIntegrityProvider();
        }
        final debugToken = _debugToken.trim();
        if (debugToken.isEmpty) {
          return const AndroidDebugProvider();
        }
        return AndroidDebugProvider(debugToken: debugToken);
    }
  }

  static bool get _usesExplicitDebugToken =>
      !kReleaseMode &&
      _androidProviderName.trim().toLowerCase() == 'debug' &&
      _debugToken.trim().isNotEmpty;

  static void _debugLog(String message) {
    if (kReleaseMode) return;
    final formatted = '[AppCheck] $message';
    debugPrint(formatted);
    developer.log(message, name: 'AppCheck');
  }
}
