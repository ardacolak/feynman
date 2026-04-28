import 'package:flutter_test/flutter_test.dart';

import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/storage/generation_cache_key_factory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('source hash ignores file and transport metadata changes', () {
    const source = IngestedSource(
      inputType: GenerationInputType.text,
      source: 'Custom text',
      titleHint: 'Cell Energy',
      transcript: 'Cells convert glucose into ATP.',
    );

    final first = GenerationCacheKeyFactory.buildSourceHash(
      request: const GenerationRequest(
        inputType: GenerationInputType.text,
        sourceLabel: 'Custom text',
        fileName: 'notes_a.txt',
        url: 'https://example.com/a',
        videoId: 'video-a',
        backendPreference: GenerationBackendPreference.auto,
      ),
      source: source,
    );
    final second = GenerationCacheKeyFactory.buildSourceHash(
      request: const GenerationRequest(
        inputType: GenerationInputType.text,
        sourceLabel: 'Custom text',
        fileName: 'notes_b.txt',
        url: 'https://example.com/b',
        videoId: 'video-b',
        backendPreference: GenerationBackendPreference.remotePreferred,
      ),
      source: source,
    );

    expect(first, second);
  });

  test('generation key changes when task, model, or prompt version changes',
      () {
    const sourceHash = 'source_hash_123';

    final base = GenerationCacheKeyFactory.buildGenerationKey(
      sourceHash: sourceHash,
      task: 'generate_note',
      outputLanguage: 'tr',
      model: 'gemini-2.5-flash-lite',
      promptVersion: 'v1',
    );
    final differentTask = GenerationCacheKeyFactory.buildGenerationKey(
      sourceHash: sourceHash,
      task: 'generate_quiz',
      outputLanguage: 'tr',
      model: 'gemini-2.5-flash-lite',
      promptVersion: 'v1',
    );
    final differentModel = GenerationCacheKeyFactory.buildGenerationKey(
      sourceHash: sourceHash,
      task: 'generate_note',
      outputLanguage: 'tr',
      model: 'gemini-2.5-pro',
      promptVersion: 'v1',
    );
    final differentPromptVersion = GenerationCacheKeyFactory.buildGenerationKey(
      sourceHash: sourceHash,
      task: 'generate_note',
      outputLanguage: 'tr',
      model: 'gemini-2.5-flash-lite',
      promptVersion: 'v2',
    );

    expect(differentTask, isNot(base));
    expect(differentModel, isNot(base));
    expect(differentPromptVersion, isNot(base));
  });
}
