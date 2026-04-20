import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ogrenme_ui_clone/features/create/data/firebase_ai_generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/application/generation_service.dart';
import 'package:ogrenme_ui_clone/features/create/data/source_ingestion.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';

import '../support/test_utils.dart';

class _StubTextIngestor implements SourceIngestor {
  const _StubTextIngestor();

  @override
  bool canIngest(GenerationRequest request) =>
      request.inputType == GenerationInputType.text;

  @override
  Future<IngestedSource> ingest(GenerationRequest request) async {
    return const IngestedSource(
      inputType: GenerationInputType.text,
      source: 'Custom text',
      titleHint: 'Fallback Title',
      transcript: 'Cells convert glucose into energy.',
      outline: <String>[
        'Cells convert glucose into energy.',
      ],
      metadata: <String, String>{
        'Origin': 'unit_test',
      },
      citations: <SourceCitation>[
        SourceCitation(
          label: 'Excerpt',
          snippet: 'Cells convert glucose into energy.',
        ),
      ],
      chunks: <SourceChunk>[
        SourceChunk(
          id: 'chunk_1',
          label: 'Chunk 1',
          text: 'Cells convert glucose into energy.',
        ),
      ],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GenerationService live gateway selection', () {
    setUp(() async {
      await prepareTestPrefs();
    });

    test('auto mode prefers firebase over backend', () async {
      int remoteCalls = 0;
      final service = GenerationService.test(
        ingestionRegistry: const SourceIngestionRegistry(
          ingestors: <SourceIngestor>[
            _StubTextIngestor(),
          ],
        ),
        firebaseAiGateway: FirebaseAiGenerationGateway(
          enabled: true,
          model: 'gemini-2.5-flash-lite',
          useVertexBackend: false,
          location: 'us-central1',
          requestRunner: (_) async {
            return const FirebaseAiGatewayResponse(
              text:
                  '{"title":"Firebase Title","summary":"Firebase summary","keyPoints":["Point A","Point B","Point C"]}',
            );
          },
        ),
        backendGateway: BackendGenerationGateway(
          endpoint: 'https://example.com/generate',
          client: MockClient((request) async {
            remoteCalls++;
            return http.Response(
              jsonEncode(<String, Object?>{
                'result': <String, Object?>{
                  'title': 'Remote Title',
                  'summary': 'Remote summary',
                  'keyPoints': <String>['Remote point'],
                  'transcript': 'Remote transcript',
                },
              }),
              200,
              headers: const <String, String>{
                'content-type': 'application/json',
              },
            );
          }),
        ),
        repository: StudyRepository.instance,
      );

      final result = await service.generate(
        const GenerationRequest(
          inputType: GenerationInputType.text,
          sourceLabel: 'Custom text',
        ),
      );

      expect(result.title, 'Firebase Title');
      expect(result.sourceMetadata['Pipeline'], 'firebase_ai_logic');
      expect(remoteCalls, 0);
    });

    test('remotePreferred uses backend before firebase', () async {
      int firebaseCalls = 0;
      final service = GenerationService.test(
        ingestionRegistry: const SourceIngestionRegistry(
          ingestors: <SourceIngestor>[
            _StubTextIngestor(),
          ],
        ),
        firebaseAiGateway: FirebaseAiGenerationGateway(
          enabled: true,
          model: 'gemini-2.5-flash-lite',
          useVertexBackend: false,
          location: 'us-central1',
          requestRunner: (_) async {
            firebaseCalls++;
            return const FirebaseAiGatewayResponse(
              text:
                  '{"title":"Firebase Title","summary":"Firebase summary","keyPoints":["Point A","Point B","Point C"]}',
            );
          },
        ),
        backendGateway: BackendGenerationGateway(
          endpoint: 'https://example.com/generate',
          client: MockClient((request) async {
            return http.Response(
              jsonEncode(<String, Object?>{
                'result': <String, Object?>{
                  'title': 'Remote Title',
                  'summary': 'Remote summary',
                  'keyPoints': <String>['Remote point'],
                  'transcript': 'Remote transcript',
                  'sourceMetadata': <String, String>{
                    'Provider': 'remote_test',
                  },
                },
              }),
              200,
              headers: const <String, String>{
                'content-type': 'application/json',
              },
            );
          }),
        ),
        repository: StudyRepository.instance,
      );

      final result = await service.generate(
        const GenerationRequest(
          inputType: GenerationInputType.text,
          sourceLabel: 'Custom text',
          backendPreference: GenerationBackendPreference.remotePreferred,
        ),
      );

      expect(result.title, 'Remote Title');
      expect(result.sourceMetadata['Provider'], 'remote_test');
      expect(firebaseCalls, 0);
    });

    test('configured live gateway failures are surfaced instead of hidden',
        () async {
      final service = GenerationService.test(
        ingestionRegistry: const SourceIngestionRegistry(
          ingestors: <SourceIngestor>[
            _StubTextIngestor(),
          ],
        ),
        firebaseAiGateway: FirebaseAiGenerationGateway(
          enabled: true,
          model: 'gemini-2.5-flash-lite',
          useVertexBackend: false,
          location: 'us-central1',
          requestRunner: (_) async {
            return const FirebaseAiGatewayResponse(text: null);
          },
        ),
        repository: StudyRepository.instance,
      );

      expect(
        service.generate(
          const GenerationRequest(
            inputType: GenerationInputType.text,
            sourceLabel: 'Custom text',
          ),
        ),
        throwsA(
          isA<GenerationFailureException>().having(
            (error) => error.message,
            'message',
            contains('empty response'),
          ),
        ),
      );
    });
  });
}
