import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/app/debug/firebase_ai_debug_probe.dart';
import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:ogrenme_ui_clone/app/security/app_check/app_check_initializer.dart';
import 'package:ogrenme_ui_clone/features/auth/data/firebase_bootstrap.dart';
import 'package:ogrenme_ui_clone/app/firebase_options.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';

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
  await AppCheckInitializer.activateIfConfigured();
  await _ensureFirebaseAiGuestSession();
  await FirebaseAiDebugProbe.runAfterBootstrap();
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

Future<void> _ensureFirebaseAiGuestSession() async {
  if (!AiDefaults.enabled || !FirebaseBootstrap.initialized) return;

  try {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  } catch (_) {
    // Firebase AI can still fall back to explicit user sign-in if
    // anonymous auth is not enabled in the Firebase project yet.
  }
}
