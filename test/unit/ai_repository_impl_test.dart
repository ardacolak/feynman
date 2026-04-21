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
          response: '''
{"title":"ATP Quiz","questions":[{"type":"definition","prompt":"What best defines ATP in the note?","options":["Energy currency","A protein","A cell wall","A lipid"],"correctIndex":0,"explanation":"The note identifies ATP as usable energy.","sourceSnippet":"ATP stores usable energy."},{"type":"cause_effect","prompt":"What follows when cells produce ATP?","options":["They lose all stored energy","Energy becomes usable for cell work","Cell walls disappear","Proteins stop forming"],"correctIndex":1,"explanation":"The note links ATP to usable cellular energy.","sourceSnippet":"ATP stores usable energy."},{"type":"true_false","prompt":"True or false: ATP stores usable energy.","options":["True","False","Cannot tell","Only outside cells"],"correctIndex":0,"explanation":"The note states this directly.","sourceSnippet":"ATP stores usable energy."},{"type":"factual_multiple_choice","prompt":"Which detail is directly supported by the note about ATP?","options":["ATP stores usable energy","ATP is a cell wall","ATP is a lipid membrane","ATP replaces glucose entirely"],"correctIndex":0,"explanation":"That detail appears in the note.","sourceSnippet":"ATP stores usable energy."},{"type":"scenario","prompt":"A student needs the note's idea in practice. Which statement fits best?","options":["ATP removes the need for energy","ATP stores usable energy for the cell","ATP only matters in geology","ATP prevents all chemical reactions"],"correctIndex":1,"explanation":"The scenario still points back to ATP storing usable energy.","sourceSnippet":"ATP stores usable energy."}]}
''',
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

      expect(result.quizQuestions, hasLength(5));
      expect(result.quizQuestions.first.correctIndex, 0);
      expect(
        result.quizQuestions.map((question) => question.type).toSet(),
        hasLength(5),
      );
    });

    test('retries quiz generation when the first response repeats structure',
        () async {
      final repository = _repository(
        gateway: _QueuedGateway(
          responses: <String>[
            '''
{"title":"Weak Quiz","questions":[{"type":"definition","prompt":"Which key point is included in ATP?","options":["ATP stores usable energy","A protein","A lipid","A wall"],"correctIndex":0,"explanation":"From the note.","sourceSnippet":"ATP stores usable energy."},{"type":"cause_effect","prompt":"Which key point is included in ATP?","options":["ATP stores usable energy","A protein","A lipid","A wall"],"correctIndex":0,"explanation":"From the note.","sourceSnippet":"ATP stores usable energy."},{"type":"true_false","prompt":"Which key point is included in ATP?","options":["ATP stores usable energy","A protein","A lipid","A wall"],"correctIndex":0,"explanation":"From the note.","sourceSnippet":"ATP stores usable energy."},{"type":"factual_multiple_choice","prompt":"Which key point is included in ATP?","options":["ATP stores usable energy","A protein","A lipid","A wall"],"correctIndex":0,"explanation":"From the note.","sourceSnippet":"ATP stores usable energy."},{"type":"scenario","prompt":"Which key point is included in ATP?","options":["ATP stores usable energy","A protein","A lipid","A wall"],"correctIndex":0,"explanation":"From the note.","sourceSnippet":"ATP stores usable energy."}]}
''',
            '''
{"title":"Strong Quiz","questions":[{"type":"definition","prompt":"What best defines ATP in the note?","options":["Energy currency","A protein","A cell wall","A lipid"],"correctIndex":0,"explanation":"The note identifies ATP as usable energy.","sourceSnippet":"ATP stores usable energy."},{"type":"cause_effect","prompt":"What happens when ATP is available to a cell?","options":["Usable energy is available","The membrane disappears","The nucleus stops working","The note becomes irrelevant"],"correctIndex":0,"explanation":"The note ties ATP to usable energy.","sourceSnippet":"ATP stores usable energy."},{"type":"true_false","prompt":"True or false: ATP stores usable energy.","options":["True","False","Cannot tell","Only in plants"],"correctIndex":0,"explanation":"The note states this directly.","sourceSnippet":"ATP stores usable energy."},{"type":"factual_multiple_choice","prompt":"Which statement about ATP is directly supported by the note?","options":["ATP stores usable energy","ATP is a cell wall","ATP replaces all proteins","ATP stops metabolism"],"correctIndex":0,"explanation":"That statement matches the note.","sourceSnippet":"ATP stores usable energy."},{"type":"scenario","prompt":"A student explains ATP to a class. Which explanation matches the note?","options":["ATP stores usable energy for cells","ATP is only decorative","ATP removes all chemical reactions","ATP replaces the cell membrane"],"correctIndex":0,"explanation":"The scenario still points to ATP storing usable energy.","sourceSnippet":"ATP stores usable energy."}]}
''',
          ],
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

      expect(result.quizQuestions, hasLength(5));
      expect(
        result.quizQuestions.map((question) => question.prompt).toSet(),
        hasLength(5),
      );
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

class _QueuedGateway implements AiGateway {
  _QueuedGateway({required this.responses});

  final List<String> responses;
  int _index = 0;

  @override
  Future<AiGatewayResponse> generateStructured(AiGatewayRequest request) async {
    final safeIndex = _index.clamp(0, responses.length - 1);
    final response = responses[safeIndex];
    _index++;
    return AiGatewayResponse(text: response, totalTokenCount: 42);
  }

  @override
  Future<AiGatewayResponse> generateText(AiGatewayRequest request) {
    throw UnimplementedError();
  }

  @override
  Stream<String> streamText(AiGatewayRequest request) {
    throw UnimplementedError();
  }
}
