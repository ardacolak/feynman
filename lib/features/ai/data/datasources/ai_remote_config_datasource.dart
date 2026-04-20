import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_remote_config_keys.dart';

typedef AiRemoteConfigLoader = Future<Map<String, Object?>?> Function();

class AiRemoteConfigDatasource {
  AiRemoteConfigDatasource({
    AiConfig? fallbackConfig,
    AiRemoteConfigLoader? remoteConfigLoader,
  })  : _fallbackConfig = fallbackConfig ?? AiDefaults.config(),
        _remoteConfigLoader = remoteConfigLoader;

  static final AiRemoteConfigDatasource instance = AiRemoteConfigDatasource();

  final AiConfig _fallbackConfig;
  final AiRemoteConfigLoader? _remoteConfigLoader;
  AiConfig? _cachedConfig;

  Future<AiConfig> load({bool forceRefresh = false}) async {
    if (_cachedConfig != null && !forceRefresh) return _cachedConfig!;
    final values = await _remoteConfigLoader?.call();
    _cachedConfig = values == null || values.isEmpty
        ? _fallbackConfig
        : _mergeRemoteValues(values);
    return _cachedConfig!;
  }

  AiConfig get cachedConfig => _cachedConfig ?? _fallbackConfig;

  @override
  String toString() {
    final config = cachedConfig;
    return 'AiRemoteConfigDatasource('
        'enabled: ${config.enabled}, '
        'model: ${config.modelName}, '
        'promptVersion: ${config.promptVersion})';
  }

  AiConfig _mergeRemoteValues(Map<String, Object?> values) {
    return _fallbackConfig.copyWith(
      enabled: _readBool(values, AiRemoteConfigKeys.enabled),
      backend: _readString(values, AiRemoteConfigKeys.backend),
      location: _readString(values, AiRemoteConfigKeys.location),
      modelName: _readString(values, AiRemoteConfigKeys.modelName),
      promptVersion: _readString(values, AiRemoteConfigKeys.promptVersion),
      dailyFreeLimit: _readInt(values, AiRemoteConfigKeys.dailyFreeLimit),
      maxInputChars: _readInt(values, AiRemoteConfigKeys.maxInputChars),
      maxOutputTokens: _readInt(values, AiRemoteConfigKeys.maxOutputTokens),
      timeoutMs: _readInt(values, AiRemoteConfigKeys.timeoutMs),
      cacheTtlMinutes: _readInt(values, AiRemoteConfigKeys.cacheTtlMinutes),
      minRequestIntervalMs:
          _readInt(values, AiRemoteConfigKeys.minRequestIntervalMs),
      summarizeEnabled: _readBool(values, AiRemoteConfigKeys.summarizeEnabled),
      quizEnabled: _readBool(values, AiRemoteConfigKeys.quizEnabled),
      flashcardsEnabled:
          _readBool(values, AiRemoteConfigKeys.flashcardsEnabled),
      noteChatEnabled: _readBool(values, AiRemoteConfigKeys.noteChatEnabled),
      debugStatusVisible:
          _readBool(values, AiRemoteConfigKeys.debugStatusVisible),
    );
  }

  String? _readString(Map<String, Object?> values, String key) {
    final raw = values[key];
    if (raw == null) return null;
    final value = raw.toString().trim();
    return value.isEmpty ? null : value;
  }

  int? _readInt(Map<String, Object?> values, String key) {
    final raw = values[key];
    return switch (raw) {
      int value => value,
      num value => value.round(),
      String value => int.tryParse(value.trim()),
      _ => null,
    };
  }

  bool? _readBool(Map<String, Object?> values, String key) {
    final raw = values[key];
    return switch (raw) {
      bool value => value,
      String value when value.trim().toLowerCase() == 'true' => true,
      String value when value.trim().toLowerCase() == 'false' => false,
      _ => null,
    };
  }
}
