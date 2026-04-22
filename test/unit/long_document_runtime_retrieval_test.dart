import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/app/text/study_content_heuristics.dart';
import 'package:ogrenme_ui_clone/features/ai/application/ai_orchestration_service.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/data/long_document_study_pipeline.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/application/flashcard_service.dart';
import 'package:ogrenme_ui_clone/features/library/application/long_document_note_context_builder.dart';
import 'package:ogrenme_ui_clone/features/library/application/quiz_service.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late StudyDatabase database;
  late StudyRepository repository;
  late FlashcardService flashcardService;
  late QuizService quizService;

  setUp(() {
    sqfliteFfiInit();
    tempDir = Directory.systemTemp.createTempSync('long_document_runtime_test');
    database = StudyDatabase(
      databasePath: p.join(tempDir.path, 'study.sqlite'),
      databaseFactory: databaseFactoryFfi,
    );
    repository = StudyRepository(database: database);
    flashcardService = FlashcardService(
      repository: repository,
      orchestrator: _DisabledFlashcardOrchestrator(),
    );
    quizService = QuizService(
      repository: repository,
      orchestrator: _DisabledQuizOrchestrator(),
    );
  });

  tearDown(() async {
    await database.deleteDatabaseFile();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('retrieval avoids header dominance and spreads selection across pages',
      () async {
    final note = await _seedLongDocumentNote(repository);
    final context = await LongDocumentNoteContextBuilder.build(
      note: note,
      repository: repository,
      targetChunks: 4,
      debugFlow: 'manual.test',
    );

    final selectedIds = context.sourceChunks.map((chunk) => chunk.id).toList();
    final selectedPages = context.sourceChunks
        .map((chunk) => '${chunk.pageStart ?? '?'}-${chunk.pageEnd ?? '?'}')
        .toList();
    final pageOneCount = context.sourceChunks
        .where((chunk) => (chunk.pageStart ?? chunk.pageEnd) == 1)
        .length;

    print('[manual] selected_chunks=$selectedIds');
    print('[manual] selected_pages=$selectedPages');

    expect(context.sourceChunks.length, greaterThanOrEqualTo(3));
    expect(pageOneCount / context.sourceChunks.length, lessThanOrEqualTo(0.5));
    expect(
      context.sourceChunks.map((chunk) => chunk.text).join(' '),
      isNot(contains('Pamukkale University Journal of Engineering Sciences')),
    );
    expect(
      context.sourceChunks.map((chunk) => chunk.summary).join(' '),
      isNot(contains('pamukkale.edu.tr')),
    );
  });

  test('fallback flashcards and quiz map back to multiple chunks and pages',
      () async {
    final note = await _seedLongDocumentNote(repository);
    final flashcardContext = await LongDocumentNoteContextBuilder.build(
      note: note,
      repository: repository,
      targetChunks: 6,
      debugFlow: 'flashcard.manual',
    );
    final quizContext = await LongDocumentNoteContextBuilder.build(
      note: note,
      repository: repository,
      targetChunks: 8,
      debugFlow: 'quiz.manual',
    );
    final flashcards = await flashcardService.loadOrCreateForNote(note);
    final questions = await quizService.loadOrCreateForNote(note);

    final flashcardMappings = flashcards.asMap().entries.map((entry) {
      final chunk = _matchChunk(flashcardContext, entry.value.sourceSnippet);
      final page = chunk?.pageLabel.isEmpty == false ? chunk!.pageLabel : '?';
      return '[${entry.key}] ${chunk?.id ?? 'unmapped'}@$page';
    }).toList(growable: false);
    final flashcardPages = flashcardMappings
        .map((entry) => entry.split('@').last)
        .where((page) => page != '?')
        .toList(growable: false);
    final questionMappings = questions.asMap().entries.map((entry) {
      final chunk = _matchChunk(quizContext, entry.value.sourceSnippet);
      final page = chunk?.pageLabel.isEmpty == false ? chunk!.pageLabel : '?';
      return '[${entry.key}] ${chunk?.id ?? 'unmapped'}@$page';
    }).toList(growable: false);
    final questionPages = questionMappings
        .map((entry) => entry.split('@').last)
        .where((page) => page != '?')
        .toList(growable: false);

    print('[manual] flashcard_source_mapping=$flashcardMappings');
    print(
      '[manual] flashcard_page_distribution=${_distributionString(flashcardPages)}',
    );
    print('[manual] quiz_source_mapping=$questionMappings');
    print(
        '[manual] quiz_page_distribution=${_distributionString(questionPages)}');

    expect(
      flashcards
          .map((card) => _matchChunk(flashcardContext, card.sourceSnippet)?.id)
          .whereType<String>()
          .toSet()
          .length,
      greaterThanOrEqualTo(3),
    );
    expect(
      questions
          .map((question) =>
              _matchChunk(quizContext, question.sourceSnippet)?.id)
          .whereType<String>()
          .toSet()
          .length,
      greaterThanOrEqualTo(3),
    );
    expect(_dominantShare(flashcardPages), lessThanOrEqualTo(0.5));
    expect(_dominantShare(questionPages), lessThanOrEqualTo(0.5));
  });
}

Future<LibraryWork> _seedLongDocumentNote(StudyRepository repository) async {
  final source = IngestedSource(
    inputType: GenerationInputType.pdf,
    source: 'PDF book or document',
    titleHint: 'Adaptive Stream Analytics for Smart Campuses',
    transcript: '''
Adaptive Stream Analytics for Smart Campuses explains how occupancy, energy, and safety events can be processed in real time across a university campus.
''',
    outline: const <String>[
      'Campus monitoring needs lower-latency anomaly detection.',
      'Kafka and Flink coordinate the stream-processing pipeline.',
      'The evaluation reports faster alerts and fewer missed incidents.',
      'The conclusion recommends multi-building deployment.',
    ],
    metadata: const <String, String>{
      LongDocumentStudyPipeline.metadataGlobalSummaryKey:
          'The paper proposes a stream analytics pipeline for campus monitoring and evaluates lower alert latency.',
      LongDocumentStudyPipeline.metadataSectionMapKey:
          'Introduction: frames the campus monitoring problem | Method: explains the Kafka and Flink processing pipeline | Results: reports lower latency and better alert precision | Conclusion: recommends multi-building deployment',
      LongDocumentStudyPipeline.metadataLearningGoalsKey:
          'Explain the campus monitoring problem | Describe the stream analytics pipeline | Interpret the latency evaluation',
    },
    chunks: const <SourceChunk>[
      SourceChunk(
        id: 'pdf_chunk_1',
        label: 'Abstract (p. 1)',
        text: '''
Pamukkale University Journal of Engineering Sciences
ISSN 1300-7009
doi:10.1234/paujes.2026.42
contact@pamukkale.edu.tr
This study introduces adaptive stream analytics for smart campuses. The system combines occupancy, energy, and safety events to reduce alert latency for campus operators.
''',
        pageStart: 1,
        pageEnd: 1,
        summary: '''
Main idea: Adaptive stream analytics reduces campus alert latency by combining occupancy, energy, and safety events.
Key concepts: Campus monitoring, Stream analytics
Source page: p. 1
''',
        concepts: <String>['Campus monitoring', 'Stream analytics'],
        relations: <String>[
          'Adaptive stream analytics combines occupancy, energy, and safety events.'
        ],
      ),
      SourceChunk(
        id: 'pdf_chunk_2',
        label: 'Introduction (p. 2)',
        text: '''
Pamukkale University Journal of Engineering Sciences
Campus operators struggle to detect overcrowding and unsafe room conditions before classes begin. The paper frames the problem as a low-latency monitoring challenge across multiple buildings.
''',
        pageStart: 2,
        pageEnd: 2,
        summary: '''
Main idea: The introduction frames campus monitoring as a low-latency anomaly-detection problem across many buildings.
Key concepts: Low-latency monitoring, Anomaly detection
Source page: p. 2
''',
        concepts: <String>['Low-latency monitoring', 'Anomaly detection'],
        relations: <String>[
          'Campus operators need alerts before unsafe conditions spread.'
        ],
      ),
      SourceChunk(
        id: 'pdf_chunk_3',
        label: 'Method (p. 3)',
        text: '''
Pamukkale University Journal of Engineering Sciences
The method uses Kafka to ingest sensor events and Flink to join room occupancy, ventilation, and badge data streams. A rule layer scores anomalies and forwards alerts to facility teams.
''',
        pageStart: 3,
        pageEnd: 3,
        summary: '''
Main idea: Kafka and Flink coordinate the stream-processing pipeline and feed a rule layer for anomaly scoring.
Key concepts: Kafka, Flink, Rule layer
Method: Kafka ingests sensor events and Flink joins occupancy, ventilation, and badge streams.
Source page: p. 3
''',
        concepts: <String>['Kafka', 'Flink', 'Rule layer'],
        relations: <String>[
          'Kafka ingests sensor events and Flink joins building data streams.'
        ],
      ),
      SourceChunk(
        id: 'pdf_chunk_4',
        label: 'Results (p. 4)',
        text: '''
Pamukkale University Journal of Engineering Sciences
The evaluation reports a 38 percent reduction in alert latency and fewer missed occupancy incidents compared with hourly batch review. Operators were able to triage building issues sooner.
''',
        pageStart: 4,
        pageEnd: 4,
        summary: '''
Main idea: The evaluation lowers alert latency and reduces missed occupancy incidents versus batch review.
Key concepts: Alert latency, Occupancy incidents
Result: The evaluation reports a 38 percent reduction in alert latency.
Source page: p. 4
''',
        concepts: <String>['Alert latency', 'Occupancy incidents'],
        relations: <String>[
          'The evaluation improves alert latency compared with batch review.'
        ],
      ),
      SourceChunk(
        id: 'pdf_chunk_5',
        label: 'Conclusion (p. 5)',
        text: '''
Pamukkale University Journal of Engineering Sciences
The conclusion recommends rolling out the pipeline across multiple campus buildings and adding predictive occupancy forecasts for future work.
''',
        pageStart: 5,
        pageEnd: 5,
        summary: '''
Main idea: The conclusion recommends multi-building deployment and predictive occupancy forecasts.
Key concepts: Multi-building deployment, Occupancy forecasting
Conclusion: The paper recommends scaling the pipeline across campus buildings.
Source page: p. 5
''',
        concepts: <String>[
          'Multi-building deployment',
          'Occupancy forecasting',
        ],
        relations: <String>[
          'The conclusion recommends scaling the pipeline across campus buildings.'
        ],
      ),
    ],
  );
  final artifact = await repository.upsertSourceArtifact(
    request: const GenerationRequest(
      inputType: GenerationInputType.pdf,
      sourceLabel: 'PDF book or document',
      fileName: 'adaptive_stream_analytics.pdf',
      filePath: 'C:\\tests\\adaptive_stream_analytics.pdf',
      pageCount: 5,
    ),
    source: source,
  );
  final note = LibraryWork(
    id: 'note_long_document_runtime',
    title: 'Adaptive Stream Analytics for Smart Campuses',
    dateTime: DateTime.utc(2026, 4, 22, 15),
    thumbnailType: WorkThumbnailType.book,
    playable: true,
    folderId: LibraryStore.allNotesId,
    source: 'PDF book or document',
    transcript: source.transcript,
    editableBody:
        'Adaptive Stream Analytics for Smart Campuses explains the monitoring problem, the Kafka and Flink pipeline, the evaluation gains, and the deployment conclusion.',
    summary:
        'A campus monitoring paper that combines stream processing with anomaly scoring and reports lower alert latency.',
    keyPoints: const <String>[
      'Campus monitoring needs lower-latency anomaly detection.',
      'Kafka and Flink coordinate the stream-processing pipeline.',
      'The evaluation reports faster alerts and fewer missed incidents.',
      'The conclusion recommends multi-building deployment.',
    ],
    sourceMetadata: source.metadata,
    sourceArtifactId: artifact.id,
  );
  await repository.insertLibraryNote(note.toDatabaseMap());
  return note;
}

SourceChunk? _matchChunk(NoteContext context, String evidence) {
  final normalized = evidence.trim();
  if (normalized.isEmpty) return null;
  final lower = normalized.toLowerCase();
  SourceChunk? best;
  var bestScore = 0.0;
  for (final chunk in context.sourceChunks) {
    var score = 0.0;
    if (lower.contains(chunk.id.toLowerCase())) {
      score += 3.0;
    }
    if (chunk.pageLabel.isNotEmpty &&
        lower.contains(chunk.pageLabel.toLowerCase())) {
      score += 2.0;
    }
    if (chunk.summary.trim().isNotEmpty &&
        StudyContentHeuristics.areSemanticallySimilar(
          chunk.summary,
          normalized,
          threshold: 0.58,
        )) {
      score += 0.9;
    }
    if (StudyContentHeuristics.areSemanticallySimilar(
      chunk.text,
      normalized,
      threshold: 0.58,
    )) {
      score += 0.6;
    }
    if (score > bestScore) {
      best = chunk;
      bestScore = score;
    }
  }
  return bestScore >= 0.9 ? best : null;
}

double _dominantShare(List<String> pages) {
  if (pages.isEmpty) return 0.0;
  final distribution = <String, int>{};
  for (final page in pages) {
    distribution.update(page, (value) => value + 1, ifAbsent: () => 1);
  }
  final dominant = distribution.values.reduce((first, second) {
    return first > second ? first : second;
  });
  return dominant / pages.length;
}

String _distributionString(List<String> pages) {
  final distribution = <String, int>{};
  for (final page in pages) {
    distribution.update(page, (value) => value + 1, ifAbsent: () => 1);
  }
  return distribution.entries
      .map((entry) => '${entry.key}:${entry.value}')
      .join(', ');
}

class _DisabledFlashcardOrchestrator extends AiOrchestrationService {
  _DisabledFlashcardOrchestrator();

  @override
  Future<FlashcardSetOutput> generateFlashcardsFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) {
    throw const AiDisabledFailure('AI is disabled for this test.');
  }
}

class _DisabledQuizOrchestrator extends AiOrchestrationService {
  _DisabledQuizOrchestrator();

  @override
  Future<QuizOutput> generateQuizFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) {
    throw const AiDisabledFailure('AI is disabled for this test.');
  }
}
