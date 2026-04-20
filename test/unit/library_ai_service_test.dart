import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/application/library_ai_service.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

import '../support/test_utils.dart';

LibraryWork _sampleNote() {
  return LibraryWork(
    id: 'note_alpha',
    title: 'Newton Laws',
    dateTime: DateTime.utc(2026, 3, 5, 10),
    thumbnailType: WorkThumbnailType.book,
    playable: false,
    folderId: 'folder_physics',
    source: 'Lecture',
    transcript: 'Force equals mass times acceleration.',
    editableBody:
        'Newton laws describe inertia, acceleration, and reaction forces.',
    summary: 'A short note about Newton laws.',
    keyPoints: <String>[
      'Inertia resists change',
      'Force equals mass times acceleration',
    ],
    sourceMetadata: <String, String>{
      'speaker': 'Prof. Ada',
    },
    citations: <SourceCitation>[
      const SourceCitation(
        label: 'Class Notes',
        snippet: 'Force equals mass times acceleration.',
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LibraryAiService', () {
    setUp(() async {
      await prepareTestPrefs();
      await LocaleController.instance.setLanguage('en');
    });

    test('askNoteQuestion builds grounded prompt and parses JSON output',
        () async {
      final note = _sampleNote();
      LibraryAiRequest? capturedRequest;
      final service = LibraryAiService(
        enabled: true,
        model: 'test-model',
        useVertexBackend: false,
        location: 'us-central1',
        requestRunner: (request) async {
          capturedRequest = request;
          return const LibraryAiResponse(
            text: '```json\n{"answer":"Use F = ma from the note."}\n```',
          );
        },
      );

      final result = await service.askNoteQuestion(
        note: note,
        question: 'What formula is highlighted?',
        history: const <LibraryAiChatMessage>[
          LibraryAiChatMessage(
            role: LibraryAiChatRole.user,
            text: 'Summarize the main equation.',
          ),
        ],
      );

      expect(result.answer, 'Use F = ma from the note.');
      expect(capturedRequest, isNotNull);
      expect(capturedRequest!.prompt, contains('What formula is highlighted?'));
      expect(capturedRequest!.prompt, contains('Recent chat history'));
      expect(capturedRequest!.prompt, contains(note.title));
      expect(capturedRequest!.prompt, contains('Prof. Ada'));
      expect(capturedRequest!.prompt, contains('Class Notes'));
      expect(capturedRequest!.generationConfig.responseMimeType,
          'application/json');
    });

    test('translateNote parses structured translation preview output',
        () async {
      final note = _sampleNote();
      LibraryAiRequest? capturedRequest;
      final responsePayload = jsonEncode(<String, Object>{
        'title': 'Newton Yasaları',
        'summary': 'Newton yasalarına dair kısa bir not.',
        'keyPoints': <String>[
          'Eylemsizlik değişime direnir',
          'Kuvvet eşittir kütle çarpı ivme',
        ],
        'editableBody':
            'Newton yasaları eylemsizlik, ivme ve tepki kuvvetlerini açıklar.',
        'transcript': 'Kuvvet eşittir kütle çarpı ivme.',
      });
      final service = LibraryAiService(
        enabled: true,
        model: 'test-model',
        useVertexBackend: false,
        location: 'us-central1',
        requestRunner: (request) async {
          capturedRequest = request;
          return LibraryAiResponse(text: responsePayload);
        },
      );

      final preview = await service.translateNote(
        note: note,
        targetLanguageCode: 'tr',
      );

      expect(preview.title, 'Newton Yasaları');
      expect(preview.summary, 'Newton yasalarına dair kısa bir not.');
      expect(preview.keyPoints, hasLength(2));
      expect(preview.targetLanguageCode, 'tr');
      expect(preview.targetLanguageLabel, isNotEmpty);
      expect(capturedRequest, isNotNull);
      expect(capturedRequest!.prompt, contains('Target language'));
      expect(capturedRequest!.prompt, contains('- Code: tr'));
      expect(capturedRequest!.prompt, contains(note.editableBody));
    });
  });
}
