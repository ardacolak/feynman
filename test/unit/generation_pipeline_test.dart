import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/application/generation_service.dart';
import 'package:ogrenme_ui_clone/features/create/data/source_ingestion.dart';
import 'package:ogrenme_ui_clone/features/create/data/youtube_transcript_client.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class _FakeYoutubeTranscriptClient implements YoutubeTranscriptClient {
  const _FakeYoutubeTranscriptClient(this.result);

  final YoutubeTranscriptResult? result;

  @override
  Future<YoutubeTranscriptResult?> fetchTranscript({
    required String videoId,
    String? preferredLanguageCode,
  }) async {
    return result;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late StudyDatabase database;
  late StudyRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('generation_pipeline_test_');
    database = StudyDatabase(
      databasePath: p.join(tempDir.path, 'study.sqlite'),
      databaseFactory: databaseFactoryFfi,
    );
    repository = StudyRepository(database: database);
  });

  tearDown(() async {
    await database.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('Generation pipeline', () {
    GenerationService localService() => GenerationService.test(
          aiGateway: const LocalGenerationGateway(),
          localGateway: const LocalGenerationGateway(),
          repository: repository,
        );

    test('pdf bytes are actually extracted into transcript', () async {
      final document = PdfDocument();
      final page = document.pages.add();
      page.graphics.drawString(
        'Photosynthesis turns sunlight into chemical energy for plants.',
        PdfStandardFont(PdfFontFamily.helvetica, 18),
      );
      final bytes = document.saveSync();
      document.dispose();

      final result = await localService().generate(
        GenerationRequest(
          inputType: GenerationInputType.pdf,
          sourceLabel: 'PDF book or document',
          outputLanguage: 'English',
          fileName: 'science.pdf',
          fileBytes: Uint8List.fromList(bytes),
          fileSizeBytes: bytes.length,
        ),
      );

      expect(result.transcript, contains('Photosynthesis'));
      expect(result.sourceMetadata['Extraction'], 'live_pdf_text');
      expect(
          result.citations
              .any((citation) => citation.label == 'Opening excerpt'),
          isTrue);
    });

    test('pdf request returns metadata and citations', () async {
      final result = await localService().generate(
        const GenerationRequest(
          inputType: GenerationInputType.pdf,
          sourceLabel: 'PDF book or document',
          outputLanguage: 'English',
          fileName: 'biology_notes.pdf',
          filePath: 'C:/docs/biology_notes.pdf',
          fileSizeBytes: 4 * 1024 * 1024,
          pageCount: 24,
        ),
      );

      expect(result.title, 'Generated Topic from PDF');
      expect(result.sourceMetadata['File'], 'biology_notes.pdf');
      expect(result.sourceMetadata['Pages'], '24 pages');
      expect(result.sourceMetadata['Pipeline'], 'pdf_ingestion_scaffold');
      expect(result.citations, isNotEmpty);
      expect(result.noteBody, contains('Source excerpts'));
    });

    test('empty pdf bytes are rejected instead of summarized as metadata',
        () async {
      final document = PdfDocument();
      document.pages.add();
      final bytes = document.saveSync();
      document.dispose();

      expect(
        () => localService().generate(
          GenerationRequest(
            inputType: GenerationInputType.pdf,
            sourceLabel: 'PDF book or document',
            outputLanguage: 'English',
            fileName: 'blank.pdf',
            fileBytes: Uint8List.fromList(bytes),
            fileSizeBytes: bytes.length,
          ),
        ),
        throwsA(
          isA<GenerationFailureException>().having(
            (error) => error.message,
            'message',
            contains('could not extract text'),
          ),
        ),
      );
    });

    test('youtube request returns grounded source payload', () async {
      final service = GenerationService.test(
        aiGateway: const LocalGenerationGateway(),
        localGateway: const LocalGenerationGateway(),
        repository: repository,
        ingestionRegistry: SourceIngestionRegistry(
          ingestors: <SourceIngestor>[
            YoutubeSourceIngestor(
              transcriptClient: const _FakeYoutubeTranscriptClient(
                YoutubeTranscriptResult(
                  transcript:
                      'Photosynthesis turns sunlight into chemical energy in plant cells.',
                  languageCode: 'en',
                  languageName: 'English',
                  autoGenerated: false,
                  citations: <SourceCitation>[
                    SourceCitation(
                      label: '00:05',
                      snippet:
                          'Photosynthesis turns sunlight into chemical energy.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

      final result = await service.generate(
        const GenerationRequest(
          inputType: GenerationInputType.youtube,
          sourceLabel: 'YouTube Video',
          outputLanguage: 'English',
          url: 'https://www.youtube.com/watch?v=test123',
          videoId: 'test123',
        ),
      );

      expect(result.title, 'Test123');
      expect(result.sourceMetadata['Video ID'], 'test123');
      expect(result.sourceMetadata['Transcript source'], 'live_caption_fetch');
      expect(result.sourceMetadata['Pipeline'], 'youtube_ingestion_scaffold');
      expect(result.transcript, contains('Photosynthesis'));
      expect(result.citations.first.snippet, contains('youtube.com'));
      expect(result.noteBody, contains('Source metadata'));
    });

    test('youtube request surfaces transcript unavailable', () async {
      final service = GenerationService.test(
        aiGateway: const LocalGenerationGateway(),
        localGateway: const LocalGenerationGateway(),
        repository: repository,
        ingestionRegistry: SourceIngestionRegistry(
          ingestors: <SourceIngestor>[
            YoutubeSourceIngestor(
              transcriptClient: const _FakeYoutubeTranscriptClient(null),
            ),
          ],
        ),
      );

      expect(
        () => service.generate(
          GenerationRequest(
            inputType: GenerationInputType.youtube,
            sourceLabel: 'YouTube Video',
            url: 'https://www.youtube.com/watch?v=notranscript123',
            videoId: 'notranscript123',
          ),
        ),
        throwsA(isA<TranscriptUnavailableException>()),
      );
    });

    test('uploaded audio transcript flows into note generation', () async {
      final result = await localService().generate(
        const GenerationRequest(
          inputType: GenerationInputType.uploadedAudio,
          sourceLabel: 'Upload Audio',
          outputLanguage: 'English',
          text:
              'Photosynthesis turns sunlight into chemical energy and powers plant growth.',
          fileName: 'science_lecture.mp3',
          filePath: '/tmp/science_lecture.mp3',
          fileSizeBytes: 1800000,
          audioDuration: Duration(minutes: 2, seconds: 14),
        ),
      );

      expect(result.transcript, contains('Photosynthesis'));
      expect(result.sourceMetadata['Transcript source'], 'whisper_local');
      expect(result.sourceMetadata['Pipeline'], 'audio_file_transcription');
      expect(result.citations.first.label, 'science_lecture.mp3');
    });

    test('uploaded audio rejects unavailable stub transcription', () async {
      expect(
        () => localService().generate(
          const GenerationRequest(
            inputType: GenerationInputType.uploadedAudio,
            sourceLabel: 'Upload Audio',
            outputLanguage: 'English',
            text: 'Transcription is unavailable in this build.',
            fileName: 'lecture.wav',
          ),
        ),
        throwsA(
          isA<GenerationFailureException>().having(
            (error) => error.message,
            'message',
            contains('transcription is not configured'),
          ),
        ),
      );
    });

    test('captured input rejects empty OCR/manual text', () async {
      expect(
        () => localService().generate(
          const GenerationRequest(
            inputType: GenerationInputType.capturedTextImage,
            sourceLabel: 'Capture Text or Image',
            hasCapturedImage: true,
            fileName: 'empty_capture.jpg',
          ),
        ),
        throwsA(
          isA<GenerationFailureException>().having(
            (error) => error.message,
            'message',
            contains('readable text'),
          ),
        ),
      );
    });
  });
}
