import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/create/data/pdf_text_extractor.dart';
import 'package:ogrenme_ui_clone/features/create/data/source_ingestion.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

class _FakePdfTextExtractionService implements PdfTextExtractionService {
  const _FakePdfTextExtractionService(this.result);

  final PdfExtractionResult? result;

  @override
  Future<PdfExtractionResult?> extract({
    required Uint8List bytes,
  }) async {
    return result;
  }
}

void main() {
  group('PdfSourceIngestor', () {
    test('derives semantic title and chunks from PDF body instead of filename',
        () async {
      const extractedText = '''
Journal of Event Systems
1486 1556103267 1
Real-Time Monitoring Infrastructure for Complex Event Detection
Abstract
This paper presents a real-time monitoring infrastructure for detecting complex events in event-driven systems. The architecture combines Kafka, Spark Streaming, and Drools to analyze click-stream data from e-commerce platforms with low latency.
1 Introduction
Event-driven commerce systems produce high-volume click-streams that require low-latency event detection.
2 Architecture
Kafka ingests the events, Spark Streaming processes the stream, and Drools evaluates complex business rules in real time.
''';

      final ingestor = PdfSourceIngestor(
        textExtractor: const _FakePdfTextExtractionService(
          PdfExtractionResult(
            text: extractedText,
            firstPageText: '''
Journal of Event Systems
1486 1556103267 1
Real-Time Monitoring Infrastructure for Complex Event Detection
Abstract
This paper presents a real-time monitoring infrastructure for detecting complex events in event-driven systems.
''',
            pageCount: 8,
            pageTexts: <String>[
              '''
Journal of Event Systems
1486 1556103267 1
Real-Time Monitoring Infrastructure for Complex Event Detection
Abstract
This paper presents a real-time monitoring infrastructure for detecting complex events in event-driven systems. The architecture combines Kafka, Spark Streaming, and Drools to analyze click-stream data from e-commerce platforms with low latency.
''',
              '''
1 Introduction
Event-driven commerce systems produce high-volume click-streams that require low-latency event detection.
''',
              '''
2 Architecture
Kafka ingests the events, Spark Streaming processes the stream, and Drools evaluates complex business rules in real time.
''',
            ],
          ),
        ),
      );

      final source = await ingestor.ingest(
        GenerationRequest(
          inputType: GenerationInputType.pdf,
          sourceLabel: 'PDF book or document',
          fileName: '1486_1556103267_1.pdf',
          fileBytes: Uint8List.fromList(<int>[1, 2, 3]),
          fileSizeBytes: 1024 * 1024,
        ),
      );

      expect(
        source.titleHint,
        'Real-Time Monitoring Infrastructure for Complex Event Detection',
      );
      expect(source.titleHint, isNot(contains('1486')));
      expect(source.transcript, contains('Kafka ingests the events'));
      expect(source.transcript, isNot(contains('1486 1556103267 1')));
      expect(
        source.outline.join(' '),
        allOf(contains('complex events'), contains('Kafka')),
      );
      expect(source.citations.map((citation) => citation.label),
          contains('Abstract excerpt'));
      expect(source.chunks.first.label, startsWith('Abstract'));
      expect(source.chunks.first.text,
          contains('real-time monitoring infrastructure'));
      expect(source.chunks.first.summary, contains('Main idea'));
      expect(source.chunks.first.pageStart, 1);
      expect(source.metadata['Study pipeline'], 'long_document_study_v1');
      expect(source.metadata['Semantic chunk count'], isNotNull);
      expect(source.metadata['Concept graph'], contains('Kafka'));
    });
  });
}
