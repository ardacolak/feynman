import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/app/text/study_content_heuristics.dart';
import 'package:ogrenme_ui_clone/features/create/data/long_document_study_pipeline.dart';

void main() {
  group('LongDocumentStudyPipeline', () {
    test('builds page-aware semantic chunks with summaries and concepts', () {
      final pageTexts = <String>[
        '''
Abstract
This paper proposes a streaming fraud detection architecture for payment events. The approach combines Kafka, Spark Streaming, and a rules engine to detect risky transactions quickly.
''',
        '''
1 Introduction
Payment platforms receive high-volume event streams, which creates a latency problem for fraud teams. The study focuses on identifying suspicious patterns before manual review.
''',
        '''
2 Architecture
Kafka ingests payment events, Spark Streaming processes event windows, and the rules engine evaluates risk policies. The components feed an alert service for analysts.
''',
        '''
3 Evaluation
The evaluation reports lower detection latency and better analyst triage compared with batch review. The conclusion recommends stream processing for time-sensitive fraud workflows.
''',
      ];
      final transcript = pageTexts.join('\n');
      final profile = StudyContentHeuristics.buildContentProfile(
        title: 'Streaming Fraud Detection Architecture',
        summary: pageTexts.first,
        noteBody: transcript,
        transcript: transcript,
        sourceKind: 'pdf',
      );

      final chunks = LongDocumentStudyPipeline.buildPdfChunks(
        transcript: transcript,
        profile: profile,
        abstractText: pageTexts.first,
        pageCount: pageTexts.length,
        pageTexts: pageTexts,
      );
      final synthesis = LongDocumentStudyPipeline.buildSynthesis(
        titleHint: 'Streaming Fraud Detection Architecture',
        transcript: transcript,
        profile: profile,
        chunks: chunks,
        abstractText: pageTexts.first,
      );
      final selected = LongDocumentStudyPipeline.selectDiverseChunks(
        chunks,
        targetCount: 3,
      );

      expect(chunks, isNotEmpty);
      expect(chunks.first.pageStart, isNotNull);
      expect(chunks.first.summary, contains('Main idea'));
      expect(chunks.expand((chunk) => chunk.concepts).join(' '),
          contains('Kafka'));
      expect(synthesis.globalSummary, contains('streaming'));
      expect(synthesis.conceptGraph.join(' '), contains('Kafka'));
      expect(selected.length, lessThanOrEqualTo(3));
      expect(selected.map((chunk) => chunk.id).toSet(),
          hasLength(selected.length));
    });
  });
}
