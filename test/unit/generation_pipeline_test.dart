import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/create/generation_models.dart';
import 'package:ogrenme_ui_clone/create/generation_service.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

void main() {
  group('Generation pipeline', () {
    test('pdf bytes are actually extracted into transcript', () async {
      final document = PdfDocument();
      final page = document.pages.add();
      page.graphics.drawString(
        'Photosynthesis turns sunlight into chemical energy for plants.',
        PdfStandardFont(PdfFontFamily.helvetica, 18),
      );
      final bytes = document.saveSync();
      document.dispose();

      final result = await GenerationService.instance.generate(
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
      final result = await GenerationService.instance.generate(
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

      expect(result.title, 'Biology Notes');
      expect(result.sourceMetadata['File'], 'biology_notes.pdf');
      expect(result.sourceMetadata['Pages'], '24 pages');
      expect(result.sourceMetadata['Pipeline'], 'pdf_ingestion_scaffold');
      expect(result.citations, isNotEmpty);
      expect(result.noteBody, contains('Source references'));
    });

    test('youtube request returns grounded source payload', () async {
      final result = await GenerationService.instance.generate(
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
      expect(result.sourceMetadata['Pipeline'], 'youtube_ingestion_scaffold');
      expect(result.citations.first.snippet, contains('youtube.com'));
      expect(result.noteBody, contains('Source metadata'));
    });

    test('youtube request surfaces transcript unavailable', () async {
      expect(
        () => GenerationService.instance.generate(
          const GenerationRequest(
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
      final result = await GenerationService.instance.generate(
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
  });
}
