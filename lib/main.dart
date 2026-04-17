import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app.dart';
import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:ogrenme_ui_clone/auth/firebase_bootstrap.dart';
import 'package:ogrenme_ui_clone/firebase_options.dart';
import 'package:ogrenme_ui_clone/subscription/subscription_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _reportReleaseReadinessIssues();
  FirebaseBootstrap.failureReason = null;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseBootstrap.initialized = true;
    FirebaseBootstrap.failureReason = null;
  } catch (error, stackTrace) {
    FirebaseBootstrap.initialized = false;
    FirebaseBootstrap.failureReason = error.toString();
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'firebase bootstrap',
        context: ErrorDescription('while initializing Firebase'),
      ),
    );
  }
  await _activateAppCheckIfConfigured();
  await _ensureFirebaseAiGuestSession();
  await SubscriptionService.instance.ensureInitialized();
  runApp(const CloneApp());
}

void _reportReleaseReadinessIssues() {
  final issues = AppEnvironment.releaseReadinessIssues;
  if (issues.isEmpty) return;

  FlutterError.reportError(
    FlutterErrorDetails(
      exception: StateError(
        [
          'Feynman AI release build is not ready for distribution.',
          ...issues.map((issue) => '- $issue'),
        ].join('\n'),
      ),
      library: 'release bootstrap',
      context: ErrorDescription('while checking release configuration'),
    ),
  );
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

Future<void> _ensureFirebaseAiGuestSession() async {
  const firebaseAiEnabled = bool.fromEnvironment(
    'FIREBASE_AI_ENABLED',
    defaultValue: false,
  );
  if (!firebaseAiEnabled || !FirebaseBootstrap.initialized) return;

  try {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  } catch (_) {
    // Firebase AI can still fall back to explicit user sign-in if
    // anonymous auth is not enabled in the Firebase project yet.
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
