import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/auth/data/firebase_bootstrap.dart';

class FirebaseAiDebugProbe {
  FirebaseAiDebugProbe._();

  static const bool enabled = bool.fromEnvironment(
    'FIREBASE_AI_DEBUG_PROBE',
    defaultValue: false,
  );
  static const bool _appCheckEnabled = bool.fromEnvironment(
    'FIREBASE_APP_CHECK_ENABLED',
    defaultValue: false,
  );
  static const String _appCheckAndroidProvider = String.fromEnvironment(
    'FIREBASE_APP_CHECK_ANDROID_PROVIDER',
    defaultValue: 'debug',
  );
  static const String _appCheckDebugToken = String.fromEnvironment(
    'FIREBASE_APP_CHECK_DEBUG_TOKEN',
  );
  static const String _prompt = "Explain gravity like I'm 10 years old";
  static const String _primaryModel = 'gemini-2.5-flash-lite';
  static const String _fallbackModel = 'gemini-1.5-flash';
  static const Duration _requestTimeout = Duration(seconds: 45);
  static const String _appCheckFixHint =
      'Fix App Check before retrying: Firebase Console > App Check > '
      'Android app ai.feynman.mobile > overflow menu > Manage debug tokens > '
      'add the debug secret from Logcat, then cold-restart the app.';

  static Future<void> runAfterBootstrap() async {
    if (!enabled) return;

    if (kReleaseMode) {
      _log(
        'Test skipped: FIREBASE_AI_DEBUG_PROBE is set, but release mode '
        'does not run debug probes.',
      );
      return;
    }

    _log('TEST STARTED: Firebase AI Logic debug probe.');
    _log(
      'Firebase bootstrap state: initialized=${FirebaseBootstrap.initialized}, '
      'failureReason=${FirebaseBootstrap.failureReason ?? 'none'}, '
      'appCount=${Firebase.apps.length}.',
    );

    if (!FirebaseBootstrap.initialized) {
      _log(
        'Firebase.initializeApp did not complete successfully. The AI test '
        'cannot run until Firebase bootstrap is fixed.',
      );
      return;
    }

    final FirebaseApp app;
    try {
      app = Firebase.app();
      _log(
        'Default Firebase app ready: name=${app.name}, '
        'projectId=${app.options.projectId}, appId=${app.options.appId}.',
      );
    } catch (error, stackTrace) {
      _logError(
        'Firebase app lookup failed after initializeApp.',
        error,
        stackTrace,
      );
      return;
    }

    final auth = FirebaseAuth.instanceFor(app: app);
    await _ensureAuthSession(auth);
    final appCheckState = await _resolveAppCheck(app);
    if (!appCheckState.canRunModelProbe) {
      _log(
        'SKIPPED: Firebase AI model calls were not attempted because App '
        'Check token acquisition failed. This is an App Check debug token / '
        'attestation issue, not a model issue, and skipping avoids duplicate '
        '403 or Too many attempts noise.',
      );
      return;
    }

    await _runModelProbe(
      app: app,
      auth: auth,
      appCheck: appCheckState.appCheck,
    );
  }

  static Future<void> _ensureAuthSession(FirebaseAuth auth) async {
    final currentUser = auth.currentUser;
    if (currentUser != null) {
      _log(
        'Firebase Auth ready: uid=${currentUser.uid}, '
        'isAnonymous=${currentUser.isAnonymous}.',
      );
      return;
    }

    _log('Firebase Auth has no current user; trying anonymous sign-in.');
    try {
      final credential =
          await auth.signInAnonymously().timeout(const Duration(seconds: 20));
      final user = credential.user;
      _log(
        'Anonymous Auth sign-in succeeded: '
        'uid=${user?.uid ?? 'unknown'}, isAnonymous=${user?.isAnonymous}.',
      );
    } catch (error, stackTrace) {
      _logError(
        'Anonymous Auth sign-in failed. The Firebase AI call will still run, '
        'but Authorization may be missing if the project requires Firebase Auth.',
        error,
        stackTrace,
      );
    }
  }

  static Future<_AppCheckProbeState> _resolveAppCheck(FirebaseApp app) async {
    if (!_appCheckEnabled) {
      _log(
        'App Check env is disabled. The Firebase AI request will not attach '
        'an App Check token. If Firebase AI Logic enforcement is enabled, run '
        'with FIREBASE_APP_CHECK_ENABLED=true and a valid provider/debug token.',
      );
      return const _AppCheckProbeState.disabled();
    }

    final appCheck = FirebaseAppCheck.instanceFor(app: app);
    _log(
      'App Check env is enabled: androidProvider=$_appCheckAndroidProvider. '
      'explicitDebugToken=${_appCheckDebugToken.trim().isNotEmpty}. '
      'Fetching a fresh App Check token to verify provider setup.',
    );
    try {
      final token =
          await appCheck.getToken(true).timeout(const Duration(seconds: 20));
      if (token == null || token.isEmpty) {
        _log(
          'APP CHECK TOKEN FAILED: token fetch returned an empty token. '
          'This is not a Firebase AI model failure. $_appCheckFixHint',
        );
        return _AppCheckProbeState.blocked(appCheck);
      }

      _log('App Check token acquired: length=${token.length}.');
      return _AppCheckProbeState.ready(appCheck);
    } catch (error, stackTrace) {
      _logError(
        'APP CHECK TOKEN FAILED: Firebase AI was not called because the App '
        'Check token could not be acquired. This is not a Firebase AI model '
        'failure. $_appCheckFixHint',
        error,
        stackTrace,
      );
      return _AppCheckProbeState.blocked(appCheck);
    }
  }

  static Future<void> _runModelProbe({
    required FirebaseApp app,
    required FirebaseAuth auth,
    required FirebaseAppCheck? appCheck,
  }) async {
    for (final modelName in const <String>[_primaryModel, _fallbackModel]) {
      _log('Trying Firebase AI Google AI model: $modelName.');
      try {
        final model = FirebaseAI.googleAI(
          app: app,
          appCheck: appCheck,
          auth: auth,
        ).generativeModel(
          model: modelName,
          generationConfig: GenerationConfig(
            maxOutputTokens: 256,
            temperature: 0.2,
          ),
        );
        final response = await model.generateContent(
          <Content>[Content.text(_prompt)],
        ).timeout(_requestTimeout);
        final text = response.text;
        _log(
          'SUCCESS with model=$modelName. response.text=${text ?? '<null>'}',
        );
        final usage = response.usageMetadata;
        if (usage != null) {
          _log(
            'Usage metadata: promptTokens=${usage.promptTokenCount}, '
            'candidateTokens=${usage.candidatesTokenCount}, '
            'totalTokens=${usage.totalTokenCount}.',
          );
        }
        return;
      } catch (error, stackTrace) {
        if (_isAppCheckAttestationFailure(error)) {
          _logError(
            'APP CHECK BLOCKED MODEL CALL: Firebase AI rejected the request '
            'before model execution because the App Check token/attestation '
            'was invalid. This is not a model failure; stopping before '
            'fallback to reduce Too many attempts noise. $_appCheckFixHint',
            error,
            stackTrace,
          );
          return;
        }

        _logError(
          'Model attempt failed: $modelName.',
          error,
          stackTrace,
        );
        if (modelName == _primaryModel) {
          _log('Falling back to model: $_fallbackModel.');
        }
      }
    }

    _log(
      'FAILED: Firebase AI debug probe exhausted both models '
      '($_primaryModel, $_fallbackModel).',
    );
  }

  static void _log(String message) {
    final formatted = '[FirebaseAI Probe] $message';
    debugPrint(formatted);
    developer.log(message, name: 'FirebaseAI Probe');
  }

  static void _logError(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    final formatted = '[FirebaseAI Probe] $message';
    debugPrint(formatted);
    debugPrint('[FirebaseAI Probe] error=$error');
    debugPrintStack(
      label: '[FirebaseAI Probe] stackTrace',
      stackTrace: stackTrace,
    );
    developer.log(
      message,
      name: 'FirebaseAI Probe',
      error: error,
      stackTrace: stackTrace,
    );
  }

  static bool _isAppCheckAttestationFailure(Object error) {
    final message = error.toString().toLowerCase();
    final mentionsAppCheck = message.contains('app check') ||
        message.contains('appcheck') ||
        message.contains('app attestation') ||
        message.contains('attestation failed');
    final isPermissionFailure = message.contains('403') ||
        message.contains('permission_denied') ||
        message.contains('permission denied');
    return message.contains('app attestation failed') ||
        message.contains('app check token') ||
        message.contains('too many attempts') ||
        (mentionsAppCheck && isPermissionFailure);
  }
}

class _AppCheckProbeState {
  const _AppCheckProbeState.disabled()
      : appCheck = null,
        canRunModelProbe = true;

  const _AppCheckProbeState.ready(this.appCheck) : canRunModelProbe = true;

  const _AppCheckProbeState.blocked(this.appCheck) : canRunModelProbe = false;

  final FirebaseAppCheck? appCheck;
  final bool canRunModelProbe;
}
