import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:ogrenme_ui_clone/features/auth/data/firebase_bootstrap.dart';

class AppCheckInitializer {
  AppCheckInitializer._();

  static Future<void> activateIfConfigured() async {
    const enabled = bool.fromEnvironment(
      'FIREBASE_APP_CHECK_ENABLED',
      defaultValue: false,
    );
    if (!enabled || !FirebaseBootstrap.initialized) return;

    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: _resolveAndroidProvider(),
      );
    } catch (_) {
      // Keep startup resilient while App Check is being rolled out. Enable
      // enforcement in Firebase Console only after debug/provider tokens are
      // verified for every release channel.
    }
  }

  static AndroidAppCheckProvider _resolveAndroidProvider() {
    const providerName = String.fromEnvironment(
      'FIREBASE_APP_CHECK_ANDROID_PROVIDER',
      defaultValue: 'debug',
    );
    switch (providerName.toLowerCase()) {
      case 'playintegrity':
      case 'play_integrity':
        return const AndroidPlayIntegrityProvider();
      case 'debug':
      default:
        final debugToken = const String.fromEnvironment(
          'FIREBASE_APP_CHECK_DEBUG_TOKEN',
        ).trim();
        if (debugToken.isEmpty) {
          return const AndroidDebugProvider();
        }
        return AndroidDebugProvider(debugToken: debugToken);
    }
  }
}
