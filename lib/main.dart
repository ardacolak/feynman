import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app.dart';
import 'package:ogrenme_ui_clone/auth/firebase_bootstrap.dart';
import 'package:ogrenme_ui_clone/firebase_options.dart';
import 'package:ogrenme_ui_clone/subscription/subscription_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseBootstrap.initialized = true;
  } catch (_) {
    FirebaseBootstrap.initialized = false;
  }
  await _activateAppCheckIfConfigured();
  await SubscriptionService.instance.ensureInitialized();
  runApp(const CloneApp());
}

Future<void> _activateAppCheckIfConfigured() async {
  const enabled = bool.fromEnvironment(
    'FIREBASE_APP_CHECK_ENABLED',
    defaultValue: false,
  );
  if (!enabled || !FirebaseBootstrap.initialized) return;

  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: _resolveAndroidAppCheckProvider(),
    );
  } catch (_) {
    // Keep Firebase initialization resilient on platforms where App Check
    // isn't configured yet.
  }
}

AndroidAppCheckProvider _resolveAndroidAppCheckProvider() {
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
