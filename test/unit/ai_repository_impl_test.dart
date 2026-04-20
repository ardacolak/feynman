import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_cache_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_quota_local_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_remote_config_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/services/ai_policy_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiRepositoryImpl', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('runs repository to gateway flow and parses summary JSON', () async {
      final gateway = _FakeGateway(
        response:
            '{"title":"Cell Energy","summary":"Cells convert glucose into ATP."}',
      );
      final repository = _repository(
        gateway: gateway,
        config: AiDefaults.config().copyWith(
          enabled: true,
          minRequestIntervalMs: 0,
        ),
      );

      final result = await repository.summarizeText(
        text: 'Cells convert glucose into ATP inside mitochondria.',
      );

      expect(result.action, AiAction.summarizeText);
      expect(result.title, 'Cell Energy');
      expect(result.text, contains('ATP'));
      expect(gateway.lastRequest?.model, 'gemini-2.5-flash-lite');
      expect(gateway.lastRequest?.responseMimeType, 'application/json');
    });

    test('parses structured quiz output', () async {
      final repository = _repository(
        gateway: _FakeGateway(
          response:
              '{"questions":[{"prompt":"What is ATP?","options":["Energy currency","A protein","A cell wall","A lipid"],"correctIndex":0,"explanation":"The note identifies ATP as energy currency.","sourceSnippet":"ATP stores usable energy."}]}',
        ),
        config: AiDefaults.config().copyWith(
          enabled: true,
          minRequestIntervalMs: 0,
        ),
      );

      final result = await repository.generateQuiz(
        text: 'ATP stores usable energy.',
        title: 'ATP',
      );

      expect(result.quizQuestions, hasLength(1));
      expect(result.quizQuestions.single.correctIndex, 0);
    });

    test('throws typed failure when feature is disabled', () async {
      final repository = _repository(
        gateway: _FakeGateway(response: '{}'),
        config: AiDefaults.config().copyWith(
          enabled: true,
          quizEnabled: false,
        ),
      );

      expect(
        () => repository.generateQuiz(text: 'A valid note for quiz.'),
        throwsA(isA<AiDisabledFailure>()),
      );
    });

    test('routes protected backend config to server-path stub', () async {
      final quota = AiQuotaLocalDatasource();
      final repository = AiRepositoryImpl(
        cacheDatasource: AiCacheDatasource(),
        remoteConfigDatasource: AiRemoteConfigDatasource(
          fallbackConfig: AiDefaults.config().copyWith(
            enabled: true,
            backend: 'protected',
            minRequestIntervalMs: 0,
          ),
        ),
        policyService: AiPolicyService(
          quotaDatasource: quota,
          premiumResolver: () async => true,
        ),
      );

      expect(
        () => repository.suggestTitle(text: 'A short note about mitochondria.'),
        throwsA(isA<AiProviderFailure>()),
      );
    });
  });
}

AiRepositoryImpl _repository({
  required AiGateway gateway,
  required AiConfig config,
}) {
  final quota = AiQuotaLocalDatasource();
  return AiRepositoryImpl(
    gateway: gateway,
    cacheDatasource: AiCacheDatasource(),
    remoteConfigDatasource: AiRemoteConfigDatasource(fallbackConfig: config),
    policyService: AiPolicyService(
      quotaDatasource: quota,
      premiumResolver: () async => true,
    ),
  );
}

class _FakeGateway implements AiGateway {
  _FakeGateway({required this.response});

  final String response;
  AiGatewayRequest? lastRequest;

  @override
  Future<AiGatewayResponse> generateStructured(AiGatewayRequest request) async {
    lastRequest = request;
    return AiGatewayResponse(text: response, totalTokenCount: 42);
  }

  @override
  Future<AiGatewayResponse> generateText(AiGatewayRequest request) async {
    lastRequest = request;
    return AiGatewayResponse(text: response, totalTokenCount: 42);
  }

  @override
  Stream<String> streamText(AiGatewayRequest request) {
    throw UnimplementedError();
  }
}
