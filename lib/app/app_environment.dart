import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/create/generation_models.dart';

class AppEnvironment {
  AppEnvironment._();

  static const String publicBaseUrl = String.fromEnvironment(
    'FEYNMAN_PUBLIC_BASE_URL',
    defaultValue: 'https://feynman.ai',
  );
  static const String accountDeletionUrl = String.fromEnvironment(
    'FEYNMAN_ACCOUNT_DELETION_URL',
    defaultValue: 'https://feynman.ai/account/delete',
  );
  static const String playStorePackageId = String.fromEnvironment(
    'FEYNMAN_PLAY_STORE_PACKAGE_ID',
    defaultValue: 'ai.feynman.mobile',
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
  );
  static const String _firebaseAiBackend = String.fromEnvironment(
    'FIREBASE_AI_BACKEND',
  );
  static const String _firebaseAiLocation = String.fromEnvironment(
    'FIREBASE_AI_LOCATION',
  );
  static const String _remoteGenerationEndpoint = String.fromEnvironment(
    'FEYNMAN_REMOTE_GENERATION_ENDPOINT',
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
      _adaptyPublicSdkKey.trim().isNotEmpty &&
      _adaptyPaywallPlacementId.trim().isNotEmpty &&
      _adaptyPremiumAccessLevel.trim().isNotEmpty;

  static bool get allowLocalGenerationFallback => !kReleaseMode;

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
    if (!hasLiveGenerationBackend) {
      issues.add(
        'Missing live AI configuration. Set FIREBASE_AI_* or FEYNMAN_REMOTE_GENERATION_ENDPOINT.',
      );
    }
    if (!isAdaptyConfigured) {
      issues.add(
        'Missing Adapty release configuration. Set ADAPTY_PUBLIC_SDK_KEY, ADAPTY_PAYWALL_PLACEMENT_ID, and ADAPTY_ACCESS_LEVEL_PREMIUM.',
      );
    }
    if (accountDeletionUrl.trim().isEmpty) {
      issues.add(
        'Missing account deletion portal URL. Set FEYNMAN_ACCOUNT_DELETION_URL.',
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
    if (trimmed.isEmpty) return 'https://feynman.ai';
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }
}
