import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/ai/application/ai_orchestration_service.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/features/create/data/ai_repository_generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

class _NoopAiRepository implements AiRepository {
  @override
  Future<AiResult> askAboutNote({
    required String note,
    required String question,
    List<String> history = const <String>[],
    NoteContext? context,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> coachFollowUp({
    required NoteContext context,
    required String userMessage,
    List<String> history = const <String>[],
    String? responseLanguage,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> evaluateExplanation({
    required NoteContext context,
    required String userExplanation,
    String? responseLanguage,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> explainText({required String text, String? title}) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> generateFlashcards({
    required String text,
    String? title,
    NoteContext? context,
    String? responseLanguage,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> generateFeynmanExplanationFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> generateNoteFromSource({
    required String sourceText,
    String? sourceLabel,
    String? sourceKind,
    String? outputLanguage,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> generateQuiz({
    required String text,
    String? title,
    NoteContext? context,
    String? responseLanguage,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> generateReviewPlan({
    required NoteContext context,
    required String gapSummary,
    String? responseLanguage,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> simplifyText({required String text}) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> suggestTitle({required String text}) {
    throw UnimplementedError();
  }

  @override
  Future<AiResult> summarizeText({required String text, String? title}) {
    throw UnimplementedError();
  }
}

class _CapturingOrchestrator extends AiOrchestrationService {
  _CapturingOrchestrator(this.output) : super(repository: _NoopAiRepository());

  final NoteOutput output;
  String? sourceText;
  List<String>? sourceChunks;
  String? sourceLabel;
  String? outputLanguage;
  String? sourceKind;

  @override
  Future<NoteOutput> generateNoteFromSource({
    required String sourceText,
    String? sourceLabel,
    String? outputLanguage,
    List<String> sourceChunks = const <String>[],
    String? sourceKind,
  }) async {
    this.sourceText = sourceText;
    this.sourceChunks = sourceChunks;
    this.sourceLabel = sourceLabel;
    this.outputLanguage = outputLanguage;
    this.sourceKind = sourceKind;
    return output;
  }
}

void main() {
  test(
      'builds PDF note context from semantic content and filters metadata output',
      () async {
    final orchestrator = _CapturingOrchestrator(
      const NoteOutput(
        title: '1486 1556103267 1',
        summary: '12 pages',
        keyPoints: <String>[
          '12 pages',
          'Kafka and Spark process click-stream events in real time.',
        ],
        noteBody:
            'The paper explains how Kafka, Spark Streaming, and Drools work together to detect complex events from e-commerce click-stream data.',
      ),
    );
    final gateway = AiRepositoryGenerationGateway(
      orchestrator: orchestrator,
    );

    final payload = await gateway.generate(
      request: const GenerationRequest(
        inputType: GenerationInputType.pdf,
        sourceLabel: 'PDF book or document',
      ),
      source: const IngestedSource(
        inputType: GenerationInputType.pdf,
        source: 'PDF book or document',
        titleHint: 'Complex Event Detection in Real-Time Monitoring',
        transcript:
            'Complex event detection in real-time monitoring systems relies on Kafka, Spark Streaming, and Drools. Click-stream events from e-commerce systems are processed with low latency.',
        outline: <String>[
          'The abstract focuses on complex event detection for event-driven systems.',
          'Kafka, Spark Streaming, and Drools form the core processing pipeline.',
        ],
        metadata: <String, String>{
          'File': '1486_1556103267_1.pdf',
          'Pages': '12 pages',
          'Size': '1 MB',
          'Extraction': 'live_pdf_text',
        },
        chunks: <SourceChunk>[
          SourceChunk(
            id: 'pdf_chunk_abstract',
            label: 'Abstract',
            text:
                'This paper presents a real-time monitoring infrastructure for detecting complex events in event-driven systems.',
          ),
          SourceChunk(
            id: 'pdf_chunk_1',
            label: 'PDF section 1',
            text:
                'Kafka ingests click-stream events, Spark Streaming processes them, and Drools evaluates complex rules.',
          ),
        ],
      ),
    );

    expect(orchestrator.sourceKind, 'pdf');
    expect(
      orchestrator.sourceText,
      allOf(
        contains(
            'Document topic candidate: Complex Event Detection in Real-Time Monitoring'),
        contains('Abstract'),
        contains('Kafka ingests click-stream events'),
      ),
    );
    expect(orchestrator.sourceText, isNot(contains('1486_1556103267_1.pdf')));
    expect(orchestrator.sourceText, isNot(contains('12 pages')));
    expect(orchestrator.sourceText, isNot(contains('1 MB')));
    expect(payload.title, 'Complex Event Detection in Real-Time Monitoring');
    expect(payload.summary,
        'Kafka and Spark process click-stream events in real time.');
    expect(
      payload.keyPoints,
      isNot(contains('12 pages')),
    );
    expect(
      payload.keyPoints.join(' '),
      contains('Kafka and Spark'),
    );
  });
}
