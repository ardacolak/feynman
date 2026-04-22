import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_cache_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_quota_local_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_remote_config_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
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
{"title":"ATP Quiz","questions":[{"type":"definition","prompt":"What best defines ATP in the note?","options":["Energy currency","A protein","A cell wall","A lipid"],"correctIndex":0,"explanation":"The note identifies ATP as usable energy.","sourceSnippet":"ATP stores usable energy."},{"type":"cause_effect","prompt":"What follows when mitochondria produce ATP?","options":["Cells lose all energy","Energy becomes usable for cell work","Cell walls disappear","Proteins stop forming"],"correctIndex":1,"explanation":"The note links ATP production to usable cellular energy.","sourceSnippet":"Mitochondria convert glucose into ATP."},{"type":"scenario","prompt":"A cell needs power for work. Which statement fits the note?","options":["ATP provides usable energy","ATP is only a cell wall","ATP prevents all chemical reactions","ATP only matters in geology"],"correctIndex":0,"explanation":"The scenario applies ATP's energy role.","sourceSnippet":"A cell uses ATP to power work."},{"type":"application","prompt":"How should a learner apply the ATP idea?","options":["Connect ATP to cell processes","Treat ATP as a lipid membrane","Ignore mitochondria","Replace glucose with a file name"],"correctIndex":0,"explanation":"The application ties ATP to cell activity.","sourceSnippet":"ATP makes energy available for cell processes."},{"type":"comparison","prompt":"How does ATP differ from raw glucose in the note?","options":["ATP stores immediately usable energy","ATP is unrelated to cells","ATP removes metabolism","ATP is a protein shell"],"correctIndex":0,"explanation":"The comparison focuses on usable stored energy.","sourceSnippet":"ATP differs from raw glucose because it stores immediately usable energy."}]}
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
{"title":"Strong Quiz","questions":[{"type":"definition","prompt":"What best defines ATP in the note?","options":["Energy currency","A protein","A cell wall","A lipid"],"correctIndex":0,"explanation":"The note identifies ATP as usable energy.","sourceSnippet":"ATP stores usable energy."},{"type":"cause_effect","prompt":"What happens when ATP is available to a cell?","options":["Usable energy is available","The membrane disappears","The nucleus stops working","The note becomes irrelevant"],"correctIndex":0,"explanation":"The note ties ATP to usable energy.","sourceSnippet":"ATP availability lets cells perform work."},{"type":"scenario","prompt":"A student explains ATP to a class. Which explanation matches the note?","options":["ATP stores usable energy for cells","ATP is only decorative","ATP removes all chemical reactions","ATP replaces the cell membrane"],"correctIndex":0,"explanation":"The scenario points to ATP's role in cell work.","sourceSnippet":"Students should describe ATP as usable cell energy."},{"type":"application","prompt":"How should the ATP concept be used in practice?","options":["Link ATP to cellular work","Use ATP as a page count","Treat ATP as unrelated decoration","Ignore the cell context"],"correctIndex":0,"explanation":"The application keeps ATP connected to cell work.","sourceSnippet":"ATP supports cellular work by carrying usable energy."},{"type":"comparison","prompt":"Which comparison is supported by the note?","options":["ATP is more immediately usable than stored glucose","ATP is the same as a cell wall","ATP replaces every protein","ATP stops metabolism"],"correctIndex":0,"explanation":"The comparison focuses on usable energy.","sourceSnippet":"ATP differs from glucose by carrying immediately usable energy."}]}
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

    test('uses derived semantic title and note body for flashcard prompts',
        () async {
      final gateway = _FakeGateway(
        response:
            '{"title":"Flashcards","cards":[{"front":"What does Kafka do?","back":"Kafka ingests click-stream events.","hint":"Kafka ingests..."}]}',
      );
      final repository = _repository(
        gateway: gateway,
        config: AiDefaults.config().copyWith(
          enabled: true,
          minRequestIntervalMs: 0,
        ),
      );

      const context = NoteContext(
        noteId: 'note_pdf',
        title: '1486 1556103267 1',
        summary: 'Complex event detection in real-time monitoring systems',
        keyPoints: <String>[
          'Kafka ingests click-stream events.',
          'Spark Streaming processes the event flow.',
          'Drools evaluates complex rules in real time.',
        ],
        noteBody:
            'Kafka, Spark Streaming, and Drools are combined to detect complex events in e-commerce monitoring systems.',
        transcript:
            'The paper focuses on complex event detection for e-commerce monitoring and explains how Kafka, Spark Streaming, and Drools interact.',
      );

      await repository.generateFlashcards(
        text: 'ignored',
        context: context,
      );

      expect(
        gateway.lastRequest?.prompt,
        contains(
          'Topic label: Complex Event Detection In Real-time Monitoring Systems',
        ),
      );
      expect(
        gateway.lastRequest?.prompt,
        isNot(contains('Topic label: 1486 1556103267 1')),
      );
      expect(gateway.lastRequest?.prompt, contains('CONCEPT SUMMARY:'));
      expect(gateway.lastRequest?.prompt, contains('NOTE BODY:'));
    });

    test('uses derived semantic title and note body for quiz prompts',
        () async {
      final gateway = _FakeGateway(
        response: '''
{"title":"Quiz","questions":[{"type":"definition","prompt":"What best defines the architecture?","options":["A Kafka Spark Drools pipeline","A color palette","A PDF filename","A page count"],"correctIndex":0,"explanation":"The note describes a stream-processing architecture.","sourceSnippet":"Kafka, Spark Streaming, and Drools are combined."},{"type":"cause_effect","prompt":"What happens when Kafka and Spark are combined?","options":["Metadata dominates","Events are processed in real time","The PDF disappears","Rules stop working"],"correctIndex":1,"explanation":"The note links the stack to real-time processing.","sourceSnippet":"Kafka feeds events into Spark Streaming for real-time processing."},{"type":"scenario","prompt":"A team wants low-latency event detection. Which choice fits the note?","options":["Use Kafka, Spark Streaming, and Drools","Focus on the file name","Ignore the event stream","Use page count as evidence"],"correctIndex":0,"explanation":"The note recommends a Kafka, Spark, and Drools pipeline.","sourceSnippet":"Low-latency event detection uses Kafka, Spark Streaming, and Drools."},{"type":"application","prompt":"How should Drools be used in the architecture?","options":["Evaluate complex rules","Replace the event stream","Store only page counts","Remove real-time processing"],"correctIndex":0,"explanation":"Drools is the rule evaluation part.","sourceSnippet":"Drools evaluates complex rules."},{"type":"comparison","prompt":"Which supported detail separates Spark from Kafka in the note?","options":["Spark processes the event flow","Kafka evaluates Drools rules","Spark is only a file name","Kafka removes monitoring"],"correctIndex":0,"explanation":"The comparison uses the role assigned to Spark.","sourceSnippet":"Spark Streaming processes the event flow."}]}
''',
      );
      final repository = _repository(
        gateway: gateway,
        config: AiDefaults.config().copyWith(
          enabled: true,
          minRequestIntervalMs: 0,
        ),
      );

      const context = NoteContext(
        noteId: 'note_pdf',
        title: '1486 1556103267 1',
        summary: 'Complex event detection in real-time monitoring systems',
        keyPoints: <String>[
          'Kafka ingests click-stream events.',
          'Spark Streaming processes the event flow.',
          'Drools evaluates complex rules in real time.',
        ],
        noteBody:
            'Kafka, Spark Streaming, and Drools are combined to detect complex events in e-commerce monitoring systems.',
        transcript:
            'The paper focuses on complex event detection for e-commerce monitoring and explains how Kafka, Spark Streaming, and Drools interact.',
      );

      await repository.generateQuiz(
        text: 'ignored',
        context: context,
      );

      expect(
        gateway.lastRequest?.prompt,
        contains(
          'Topic label: Complex Event Detection In Real-time Monitoring Systems',
        ),
      );
      expect(
        gateway.lastRequest?.prompt,
        isNot(contains('Topic label: 1486 1556103267 1')),
      );
      expect(gateway.lastRequest?.prompt, contains('CONCEPT SUMMARY:'));
      expect(gateway.lastRequest?.prompt, contains('NOTE BODY:'));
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
