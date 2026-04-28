import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

class _FakeGenerationGateway implements GenerationGateway {
  _FakeGenerationGateway({
    this.payload,
    this.failure,
  });

  final GatewayGenerationPayload? payload;
  final GenerationFailureException? failure;
  int calls = 0;

  @override
  Future<GatewayGenerationPayload> generate({
    required GenerationRequest request,
    required IngestedSource source,
  }) async {
    calls++;
    final configuredFailure = failure;
    if (configuredFailure != null) throw configuredFailure;
    final configuredPayload = payload;
    if (configuredPayload == null) {
      throw const GenerationFailureException('Fake gateway has no payload.');
    }
    return configuredPayload;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GenerationService live gateway selection', () {
    setUp(() async {
      await prepareTestPrefs();
    });

    test('auto mode prefers ai gateway over backend', () async {
      int remoteCalls = 0;
      final aiGateway = _FakeGenerationGateway(
        payload: const GatewayGenerationPayload(
          title: 'AI Title',
          summary: 'AI summary',
          keyPoints: <String>['Point A', 'Point B', 'Point C'],
          transcript: 'Cells convert glucose into energy.',
          metadata: <String, String>{
            'Pipeline': 'ai_repository_generation',
          },
          noteBody: 'AI note body',
        ),
      );
      final service = GenerationService.test(
        ingestionRegistry: const SourceIngestionRegistry(
          ingestors: <SourceIngestor>[
            _StubTextIngestor(),
          ],
        ),
        aiGateway: aiGateway,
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

      expect(result.title, 'AI Title');
      expect(result.sourceMetadata['Pipeline'], 'ai_repository_generation');
      expect(remoteCalls, 0);
      expect(aiGateway.calls, 1);
    });

    test('remotePreferred uses backend before ai gateway', () async {
      final aiGateway = _FakeGenerationGateway(
        payload: const GatewayGenerationPayload(
          title: 'AI Title',
          summary: 'AI summary',
          keyPoints: <String>['Point A'],
          transcript: 'AI transcript',
          metadata: <String, String>{
            'Pipeline': 'ai_repository_generation',
          },
        ),
      );
      final service = GenerationService.test(
        ingestionRegistry: const SourceIngestionRegistry(
          ingestors: <SourceIngestor>[
            _StubTextIngestor(),
          ],
        ),
        aiGateway: aiGateway,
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
      expect(aiGateway.calls, 0);
    });

    test('gateway failures are surfaced when all candidates fail', () async {
      final service = GenerationService.test(
        ingestionRegistry: const SourceIngestionRegistry(
          ingestors: <SourceIngestor>[
            _StubTextIngestor(),
          ],
        ),
        aiGateway: _FakeGenerationGateway(
          failure: const GenerationFailureException(
            'AI returned an empty response.',
          ),
        ),
        localGateway: _FakeGenerationGateway(
          failure: const GenerationFailureException(
            'AI returned an empty response.',
          ),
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

    test(
        'cache groundwork reuses generation for normalized content despite file metadata changes',
        () async {
      final aiGateway = _FakeGenerationGateway(
        payload: const GatewayGenerationPayload(
          title: 'AI Title',
          summary: 'AI summary',
          keyPoints: <String>['Point A', 'Point B'],
          transcript: 'Cells convert glucose into energy.',
          metadata: <String, String>{
            'Pipeline': 'ai_repository_generation',
          },
          noteBody: 'AI note body',
        ),
      );
      final service = GenerationService.test(
        ingestionRegistry: const SourceIngestionRegistry(
          ingestors: <SourceIngestor>[
            _StubTextIngestor(),
          ],
        ),
        aiGateway: aiGateway,
        repository: StudyRepository.instance,
      );

      final first = await service.generate(
        const GenerationRequest(
          inputType: GenerationInputType.text,
          sourceLabel: 'Custom text',
          fileName: 'draft_a.txt',
          url: 'https://example.com/a',
        ),
      );
      final second = await service.generate(
        const GenerationRequest(
          inputType: GenerationInputType.text,
          sourceLabel: 'Custom text',
          fileName: 'draft_b.txt',
          url: 'https://example.com/b',
        ),
      );

      expect(aiGateway.calls, 1);
      expect(second.generationRecordId, first.generationRecordId);
      expect(second.title, first.title);
    });
  });
}
