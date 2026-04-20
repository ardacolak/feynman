import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

void main() {
  test('backend gateway posts ingested source and parses response', () async {
    final gateway = BackendGenerationGateway(
      endpoint: 'https://example.com/generate',
      client: MockClient((request) async {
        expect(request.method, 'POST');
        final decoded = jsonDecode(request.body) as Map<String, dynamic>;
        expect(decoded['schemaVersion'], 1);
        expect(decoded['task'], 'note');
        expect(decoded['request'], isA<Map>());
        expect(decoded['source'], isA<Map>());

        return http.Response(
          jsonEncode(
            {
              'result': {
                'title': 'Remote Topic',
                'summary': 'Remote summary',
                'keyPoints': ['Point A', 'Point B'],
                'transcript': 'Remote transcript',
                'sourceMetadata': {
                  'Provider': 'unit_test',
                },
                'model': 'test-model',
                'pipelineVersion': 'note-v1',
                'citations': [
                  {
                    'label': '00:10',
                    'snippet': 'Remote citation snippet',
                  },
                ],
              },
            },
          ),
          200,
          headers: const {'content-type': 'application/json'},
        );
      }),
    );

    final payload = await gateway.generate(
      request: const GenerationRequest(
        inputType: GenerationInputType.youtube,
        sourceLabel: 'YouTube Video',
        url: 'https://youtube.com/watch?v=test123',
        videoId: 'test123',
      ),
      source: const IngestedSource(
        inputType: GenerationInputType.youtube,
        source: 'YouTube Video',
        titleHint: 'Fallback Topic',
        transcript: 'Fallback transcript',
        outline: ['Fallback point'],
      ),
    );

    expect(payload.title, 'Remote Topic');
    expect(payload.summary, 'Remote summary');
    expect(payload.keyPoints, ['Point A', 'Point B']);
    expect(payload.transcript, 'Remote transcript');
    expect(payload.metadata['Provider'], 'unit_test');
    expect(payload.metadata['Model'], 'test-model');
    expect(payload.metadata['Pipeline version'], 'note-v1');
    expect(payload.citations.single.label, '00:10');
  });
}
