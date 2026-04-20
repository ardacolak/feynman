import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_remote_config_keys.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_remote_config_datasource.dart';

void main() {
  group('AiRemoteConfigDatasource', () {
    test('uses local defaults when no remote loader is provided', () async {
      final datasource = AiRemoteConfigDatasource(
        fallbackConfig: AiDefaults.config().copyWith(enabled: true),
      );

      final config = await datasource.load();

      expect(config.enabled, isTrue);
      expect(config.modelName, AiDefaults.defaultModelName);
    });

    test('merges remote values over safe local defaults', () async {
      final datasource = AiRemoteConfigDatasource(
        fallbackConfig: AiDefaults.config().copyWith(
          enabled: false,
          modelName: 'local-model',
          maxOutputTokens: 512,
        ),
        remoteConfigLoader: () async => <String, Object?>{
          AiRemoteConfigKeys.enabled: 'true',
          AiRemoteConfigKeys.backend: 'protected',
          AiRemoteConfigKeys.modelName: 'gemini-2.5-flash-lite',
          AiRemoteConfigKeys.maxOutputTokens: '384',
          AiRemoteConfigKeys.quizEnabled: false,
        },
      );

      final config = await datasource.load();

      expect(config.enabled, isTrue);
      expect(config.backend, 'protected');
      expect(config.modelName, 'gemini-2.5-flash-lite');
      expect(config.maxOutputTokens, 384);
      expect(config.quizEnabled, isFalse);
      expect(config.flashcardsEnabled, isTrue);
    });
  });
}
