import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';

class AppEnvironment {
  AppEnvironment._();

  static const String _defaultPublicBaseUrl = 'https://feynman.ai';
  static const String _defaultAccountDeletionUrl =
      'https://feynman.ai/account/delete';
  static const String _defaultPlayStorePackageId = 'ai.feynman.mobile';

  static const String publicBaseUrl = String.fromEnvironment(
    'FEYNMAN_PUBLIC_BASE_URL',
    defaultValue: _defaultPublicBaseUrl,
  );
  static const String accountDeletionUrl = String.fromEnvironment(
    'FEYNMAN_ACCOUNT_DELETION_URL',
    defaultValue: _defaultAccountDeletionUrl,
  );
  static const String playStorePackageId = String.fromEnvironment(
    'FEYNMAN_PLAY_STORE_PACKAGE_ID',
    defaultValue: _defaultPlayStorePackageId,
  );
  static const String releaseChannel = String.fromEnvironment(
    'FEYNMAN_RELEASE_CHANNEL',
    defaultValue: 'closed-test',
  );

  static const String _adaptyPublicSdkKey = String.fromEnvironment(
    'ADAPTY_PUBLIC_SDK_KEY',
  );
  static const String _adaptyPaywallPlacementId = String.fromEnvironment(
    'ADAPTY_PAYWALL_PLACEMENT_ID',
  );
  static const String _adaptyPremiumAccessLevel = String.fromEnvironment(
    'ADAPTY_ACCESS_LEVEL_PREMIUM',
  );
  static const bool _firebaseAiEnabled = bool.fromEnvironment(
    'FIREBASE_AI_ENABLED',
    defaultValue: false,
  );
  static const String _firebaseAiModel = String.fromEnvironment(
    'FIREBASE_AI_MODEL',
    defaultValue: AiDefaults.modelName,
  );
  static const String _firebaseAiBackend = String.fromEnvironment(
    'FIREBASE_AI_BACKEND',
    defaultValue: AiDefaults.backend,
  );
  static const String _firebaseAiLocation = String.fromEnvironment(
    'FIREBASE_AI_LOCATION',
    defaultValue: AiDefaults.location,
  );
  static const String _remoteGenerationEndpoint = String.fromEnvironment(
    'FEYNMAN_REMOTE_GENERATION_ENDPOINT',
  );
  static const bool _firebaseAppCheckEnabled = bool.fromEnvironment(
    'FIREBASE_APP_CHECK_ENABLED',
    defaultValue: false,
  );
  static const String _firebaseAppCheckAndroidProvider = String.fromEnvironment(
    'FIREBASE_APP_CHECK_ANDROID_PROVIDER',
    defaultValue: 'debug',
  );
  static const bool _uploadedAudioFlowEnabled = bool.fromEnvironment(
    'FEYNMAN_ENABLE_UPLOADED_AUDIO_FLOW',
    defaultValue: false,
  );
  static const bool _recordedAudioFlowEnabled = bool.fromEnvironment(
    'FEYNMAN_ENABLE_RECORDED_AUDIO_FLOW',
    defaultValue: true,
  );

  static bool get isReleaseBuild => kReleaseMode;

  static bool get isFirebaseAiConfigured =>
      _firebaseAiEnabled &&
      _firebaseAiModel.trim().isNotEmpty &&
      _firebaseAiBackend.trim().isNotEmpty &&
      _firebaseAiLocation.trim().isNotEmpty;

  static bool get isRemoteGenerationConfigured =>
      _remoteGenerationEndpoint.trim().isNotEmpty;

  static bool get hasLiveGenerationBackend =>
      isFirebaseAiConfigured || isRemoteGenerationConfigured;

  static bool get isAdaptyConfigured =>
      PremiumAccessPolicy.entryPointsEnabled &&
      _adaptyPublicSdkKey.trim().isNotEmpty &&
      _adaptyPaywallPlacementId.trim().isNotEmpty &&
      _adaptyPremiumAccessLevel.trim().isNotEmpty;

  static bool get hasAnyAdaptyConfiguration =>
      PremiumAccessPolicy.entryPointsEnabled &&
      (_adaptyPublicSdkKey.trim().isNotEmpty ||
          _adaptyPaywallPlacementId.trim().isNotEmpty ||
          _adaptyPremiumAccessLevel.trim().isNotEmpty);

  static bool get allowLocalGenerationFallback => !kReleaseMode;

  static String get expectedAndroidPackageId => _defaultPlayStorePackageId;

  static bool shouldExposeCreateFlow(GenerationInputType inputType) {
    if (!kReleaseMode) return true;
    if (!hasLiveGenerationBackend) return false;

    switch (inputType) {
      case GenerationInputType.text:
      case GenerationInputType.pdf:
      case GenerationInputType.youtube:
      case GenerationInputType.capturedTextImage:
        return true;
      case GenerationInputType.recordedAudio:
        return _recordedAudioFlowEnabled;
      case GenerationInputType.uploadedAudio:
        return _uploadedAudioFlowEnabled;
    }
  }

  static bool shouldRequireGroundedIngestion(GenerationInputType inputType) {
    return kReleaseMode &&
        (inputType == GenerationInputType.pdf ||
            inputType == GenerationInputType.youtube);
  }

  static bool shouldExposePremiumNoteActions({
    required bool runtimeConfigured,
  }) {
    if (!kReleaseMode) return true;
    return runtimeConfigured;
  }

  static Uri get appUri => Uri.parse('${_normalizedBaseUrl()}/app');

  static Uri get pricingUri => Uri.parse('${_normalizedBaseUrl()}/pricing');

  static Uri get privacyUri => Uri.parse('${_normalizedBaseUrl()}/privacy');

  static Uri get termsUri => Uri.parse('${_normalizedBaseUrl()}/terms');

  static Uri get supportUri => Uri.parse('${_normalizedBaseUrl()}/support');

  static Uri get accountDeletionUri => Uri.parse(accountDeletionUrl.trim());

  static Uri get playStoreUri => Uri.parse(
        'https://play.google.com/store/apps/details?id=$playStorePackageId',
      );

  static List<String> get releaseReadinessIssues {
    if (!kReleaseMode) return const <String>[];

    final issues = <String>[];
    final publicBase = _parseHttpsUri(publicBaseUrl);
    if (publicBase == null) {
      issues.add(
        'FEYNMAN_PUBLIC_BASE_URL must be a valid HTTPS URL.',
      );
    } else if (_isDisallowedReleaseHost(publicBase)) {
      issues.add(
        'FEYNMAN_PUBLIC_BASE_URL must point to a public production host.',
      );
    }

    final deletionUri = _parseHttpsUri(accountDeletionUrl);
    if (deletionUri == null) {
      issues.add(
        'FEYNMAN_ACCOUNT_DELETION_URL must be a valid HTTPS URL.',
      );
    } else if (_isDisallowedReleaseHost(deletionUri)) {
      issues.add(
        'FEYNMAN_ACCOUNT_DELETION_URL must point to a public production host.',
      );
    }

    if (_firebaseAiEnabled) {
      if (!isFirebaseAiConfigured) {
        issues.add(
          'Missing live Firebase AI configuration. Set FIREBASE_AI_MODEL, FIREBASE_AI_BACKEND, and FIREBASE_AI_LOCATION.',
        );
      }
    } else if (!isRemoteGenerationConfigured) {
      issues.add(
        'Missing live AI configuration. Set FIREBASE_AI_* or FEYNMAN_REMOTE_GENERATION_ENDPOINT.',
      );
    }
    if (isRemoteGenerationConfigured) {
      final remoteUri = _parseHttpsUri(_remoteGenerationEndpoint);
      if (remoteUri == null) {
        issues.add(
          'FEYNMAN_REMOTE_GENERATION_ENDPOINT must be a valid HTTPS URL in release builds.',
        );
      } else if (_isDisallowedReleaseHost(remoteUri)) {
        issues.add(
          'FEYNMAN_REMOTE_GENERATION_ENDPOINT must point to a public production host.',
        );
      }
    }
    if (hasAnyAdaptyConfiguration && !isAdaptyConfigured) {
      issues.add(
        'Adapty release configuration is partial. Set ADAPTY_PUBLIC_SDK_KEY, ADAPTY_PAYWALL_PLACEMENT_ID, and ADAPTY_ACCESS_LEVEL_PREMIUM together or remove all three values.',
      );
    }
    if (playStorePackageId.trim() != expectedAndroidPackageId) {
      issues.add(
        'FEYNMAN_PLAY_STORE_PACKAGE_ID must match ai.feynman.mobile.',
      );
    }
    if (_firebaseAppCheckEnabled &&
        _firebaseAppCheckAndroidProvider.trim().toLowerCase() !=
            'play_integrity') {
      issues.add(
        'FIREBASE_APP_CHECK_ANDROID_PROVIDER must be play_integrity in release builds.',
      );
    }
    return issues;
  }

  static void assertReleaseReady() {
    final issues = releaseReadinessIssues;
    if (issues.isEmpty) return;

    throw StateError(
      [
        'Feynman AI release build is not ready for distribution.',
        ...issues.map((issue) => '- $issue'),
      ].join('\n'),
    );
  }

  static String _normalizedBaseUrl() {
    final trimmed = publicBaseUrl.trim();
    if (trimmed.isEmpty) return _defaultPublicBaseUrl;
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  static Uri? _parseHttpsUri(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.scheme != 'https') {
      return null;
    }
    if ((uri.host).trim().isEmpty) return null;
    return uri;
  }

  static bool _isDisallowedReleaseHost(Uri uri) {
    final host = uri.host.toLowerCase();
    if (host.isEmpty) return true;
    return host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '10.0.2.2' ||
        host == 'example.com' ||
        host.endsWith('.example.com');
  }
}
