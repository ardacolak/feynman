import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/create/application/generate_result_actions.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('persistGeneratedResultAsNote', () {
    setUp(() async {
      await prepareTestPrefs();
    });

    test('saves the generated result as a library note', () async {
      const result = GenerationResult(
        source: 'Custom text',
        title: 'Cell Respiration',
        summary: 'Cells convert glucose into usable energy.',
        keyPoints: <String>[
          'Glucose is broken down for ATP.',
          'Mitochondria are central to the process.',
        ],
        transcript: 'Cells convert glucose into usable energy with oxygen.',
        noteBody: 'Cell Respiration\n\nSummary\nCells convert glucose.',
        sourceMetadata: <String, String>{
          'Pipeline': 'firebase_ai_logic',
        },
        citations: <SourceCitation>[
          SourceCitation(
            label: 'Transcript excerpt',
            snippet: 'Cells convert glucose into usable energy with oxygen.',
          ),
        ],
      );

      final note = await persistGeneratedResultAsNote(result);

      expect(note.title, 'Cell Respiration');
      expect(note.generationRecordId, isNull);
      expect(note.keyPoints, hasLength(2));
      expect(note.sourceMetadata['Pipeline'], 'firebase_ai_logic');
      expect(note.citations.single.label, 'Transcript excerpt');

      await LibraryStore.instance.ensureInitialized();
      expect(
        LibraryStore.instance.works.any(
          (entry) =>
              entry.generationRecordId == null &&
              entry.title == 'Cell Respiration',
        ),
        isTrue,
      );
    });
  });
}
