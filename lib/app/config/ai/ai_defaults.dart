import 'package:flutter/foundation.dart';

class AiDefaults {
  AiDefaults._();

  static const String defaultBackend = 'google';
  static const String defaultLocation = 'us-central1';
  static const String defaultModelName = 'gemini-2.5-flash-lite';
  static const String defaultPromptVersion = 'v1';

  static final bool enabled = _resolveEnabled();
  static const String backend = String.fromEnvironment(
    'FIREBASE_AI_BACKEND',
    defaultValue: defaultBackend,
  );
  static const String location = String.fromEnvironment(
    'FIREBASE_AI_LOCATION',
    defaultValue: defaultLocation,
  );
  static const String modelName = String.fromEnvironment(
    'FIREBASE_AI_MODEL',
    defaultValue: defaultModelName,
  );
  static const String promptVersion = String.fromEnvironment(
    'FIREBASE_AI_PROMPT_VERSION',
    defaultValue: defaultPromptVersion,
  );

  static const int dailyFreeLimit = int.fromEnvironment(
    'FIREBASE_AI_DAILY_FREE_LIMIT',
    defaultValue: 6,
  );
  static const int maxInputChars = int.fromEnvironment(
    'FIREBASE_AI_MAX_INPUT_CHARS',
    defaultValue: 12000,
  );
  static const int maxOutputTokens = int.fromEnvironment(
    'FIREBASE_AI_MAX_OUTPUT_TOKENS',
    defaultValue: 512,
  );
  static const int timeoutMs = int.fromEnvironment(
    'FIREBASE_AI_TIMEOUT_MS',
    defaultValue: 18000,
  );
  static const Duration timeout = Duration(milliseconds: timeoutMs);
  static const int cacheTtlMinutes = int.fromEnvironment(
    'FIREBASE_AI_CACHE_TTL_MINUTES',
    defaultValue: 10,
  );
  static const int minRequestIntervalMs = int.fromEnvironment(
    'FIREBASE_AI_MIN_REQUEST_INTERVAL_MS',
    defaultValue: 2500,
  );

  static const double temperature = 0.25;

  static AiConfig config() {
    return AiConfig(
      enabled: enabled,
      backend: backend,
      location: location,
      modelName: modelName,
      promptVersion: promptVersion,
      dailyFreeLimit: dailyFreeLimit,
      maxInputChars: maxInputChars,
      maxOutputTokens: maxOutputTokens,
      timeoutMs: timeoutMs,
      cacheTtlMinutes: cacheTtlMinutes,
      minRequestIntervalMs: minRequestIntervalMs,
      temperature: temperature,
      summarizeEnabled: true,
      quizEnabled: true,
      flashcardsEnabled: true,
      noteChatEnabled: true,
      debugStatusVisible: kDebugMode,
    );
  }

  static bool _resolveEnabled() {
    if (const bool.hasEnvironment('FIREBASE_AI_ENABLED')) {
      return const bool.fromEnvironment(
        'FIREBASE_AI_ENABLED',
        defaultValue: false,
      );
    }
    return !kReleaseMode;
  }
}

@immutable
class AiConfig {
  const AiConfig({
    required this.enabled,
    required this.backend,
    required this.location,
    required this.modelName,
    required this.promptVersion,
    required this.dailyFreeLimit,
    required this.maxInputChars,
    required this.maxOutputTokens,
    required this.timeoutMs,
    required this.cacheTtlMinutes,
    required this.minRequestIntervalMs,
    required this.temperature,
    required this.summarizeEnabled,
    required this.quizEnabled,
    required this.flashcardsEnabled,
    required this.noteChatEnabled,
    required this.debugStatusVisible,
  });

  final bool enabled;
  final String backend;
  final String location;
  final String modelName;
  final String promptVersion;
  final int dailyFreeLimit;
  final int maxInputChars;
  final int maxOutputTokens;
  final int timeoutMs;
  final int cacheTtlMinutes;
  final int minRequestIntervalMs;
  final double temperature;
  final bool summarizeEnabled;
  final bool quizEnabled;
  final bool flashcardsEnabled;
  final bool noteChatEnabled;
  final bool debugStatusVisible;

  bool get usesVertexBackend => backend.trim().toLowerCase() == 'vertex';
  Duration get timeout => Duration(milliseconds: timeoutMs);
  Duration get cacheTtl => Duration(minutes: cacheTtlMinutes);
  Duration get minRequestInterval =>
      Duration(milliseconds: minRequestIntervalMs);

  AiConfig copyWith({
    bool? enabled,
    String? backend,
    String? location,
    String? modelName,
    String? promptVersion,
    int? dailyFreeLimit,
    int? maxInputChars,
    int? maxOutputTokens,
    int? timeoutMs,
    int? cacheTtlMinutes,
    int? minRequestIntervalMs,
    double? temperature,
    bool? summarizeEnabled,
    bool? quizEnabled,
    bool? flashcardsEnabled,
    bool? noteChatEnabled,
    bool? debugStatusVisible,
  }) {
    return AiConfig(
      enabled: enabled ?? this.enabled,
      backend: backend ?? this.backend,
      location: location ?? this.location,
      modelName: modelName ?? this.modelName,
      promptVersion: promptVersion ?? this.promptVersion,
      dailyFreeLimit: dailyFreeLimit ?? this.dailyFreeLimit,
      maxInputChars: maxInputChars ?? this.maxInputChars,
      maxOutputTokens: maxOutputTokens ?? this.maxOutputTokens,
      timeoutMs: timeoutMs ?? this.timeoutMs,
      cacheTtlMinutes: cacheTtlMinutes ?? this.cacheTtlMinutes,
      minRequestIntervalMs: minRequestIntervalMs ?? this.minRequestIntervalMs,
      temperature: temperature ?? this.temperature,
      summarizeEnabled: summarizeEnabled ?? this.summarizeEnabled,
      quizEnabled: quizEnabled ?? this.quizEnabled,
      flashcardsEnabled: flashcardsEnabled ?? this.flashcardsEnabled,
      noteChatEnabled: noteChatEnabled ?? this.noteChatEnabled,
      debugStatusVisible: debugStatusVisible ?? this.debugStatusVisible,
    );
  }
}
