import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/create/data/firebase_ai_generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

void main() {
  group('FirebaseAiGenerationGateway', () {
    test('parses structured response and preserves grounding metadata',
        () async {
      FirebaseAiGatewayRequest? capturedRequest;
      final gateway = FirebaseAiGenerationGateway(
        enabled: true,
        model: 'gemini-2.5-flash-lite',
        useVertexBackend: false,
        location: 'us-central1',
        requestRunner: (request) async {
          capturedRequest = request;
          return const FirebaseAiGatewayResponse(
            text:
                '{"title":"Cell Respiration","summary":"Explains how cells convert glucose into usable energy.","keyPoints":["Glucose is broken down for ATP.","Mitochondria play a central role.","Oxygen supports efficient energy release."]}',
            promptTokenCount: 123,
            candidatesTokenCount: 45,
            totalTokenCount: 168,
          );
        },
      );

      final payload = await gateway.generate(
        request: const GenerationRequest(
          inputType: GenerationInputType.text,
          sourceLabel: 'Custom text',
          outputLanguage: 'English',
        ),
        source: const IngestedSource(
          inputType: GenerationInputType.text,
          source: 'Custom text',
          titleHint: 'Respiration Notes',
          transcript: 'Cells break down glucose to release energy.',
          outline: ['Glucose', 'ATP'],
          metadata: {'Origin': 'unit_test'},
          citations: [
            SourceCitation(
              label: 'Excerpt',
              snippet: 'Cells break down glucose to release energy.',
            ),
          ],
          chunks: [
            SourceChunk(
              id: 'chunk_1',
              label: 'Chunk 1',
              text: 'Cells break down glucose to release energy.',
            ),
          ],
        ),
      );

      expect(capturedRequest, isNotNull);
      expect(capturedRequest!.model, 'gemini-2.5-flash-lite');
      expect(capturedRequest!.useVertexBackend, isFalse);
      expect(payload.title, 'Cell Respiration');
      expect(payload.summary, contains('usable energy'));
      expect(payload.keyPoints, hasLength(3));
      expect(payload.transcript, contains('glucose'));
      expect(payload.metadata['Origin'], 'unit_test');
      expect(payload.metadata['Pipeline'], 'firebase_ai_logic');
      expect(payload.metadata['LLM model'], 'gemini-2.5-flash-lite');
      expect(payload.metadata['LLM total tokens'], '168');
      expect(payload.citations.single.label, 'Excerpt');
    });

    test('throws when firebase ai is disabled', () {
      final gateway = FirebaseAiGenerationGateway(
        enabled: false,
        model: 'gemini-2.5-flash-lite',
        useVertexBackend: false,
        location: 'us-central1',
      );

      expect(
        () => gateway.generate(
          request: const GenerationRequest(
            inputType: GenerationInputType.text,
            sourceLabel: 'Custom text',
          ),
          source: const IngestedSource(
            inputType: GenerationInputType.text,
            source: 'Custom text',
            titleHint: 'Fallback',
            transcript: 'Transcript',
          ),
        ),
        throwsA(
          isA<GenerationFailureException>().having(
            (error) => error.message,
            'message',
            contains('not configured'),
          ),
        ),
      );
    });
  });
}
