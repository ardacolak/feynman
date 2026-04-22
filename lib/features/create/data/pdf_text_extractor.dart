import 'dart:typed_data';

import 'package:ogrenme_ui_clone/app/text/study_content_heuristics.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfExtractionResult {
  final String text;
  final int pageCount;
  final String firstPageText;
  final List<String> pageTexts;

  const PdfExtractionResult({
    required this.text,
    required this.pageCount,
    required this.firstPageText,
    this.pageTexts = const <String>[],
  });
}

abstract class PdfTextExtractionService {
  Future<PdfExtractionResult?> extract({
    required Uint8List bytes,
  });
}

class SyncfusionPdfTextExtractionService implements PdfTextExtractionService {
  const SyncfusionPdfTextExtractionService();

  @override
  Future<PdfExtractionResult?> extract({
    required Uint8List bytes,
  }) async {
    if (bytes.isEmpty) return null;

    try {
      final document = PdfDocument(inputBytes: bytes);
      try {
        final pageCount = document.pages.count;
        final extractor = PdfTextExtractor(document);
        final rawText = extractor.extractText(layoutText: true);
        final firstPageRawText = pageCount == 0
            ? ''
            : extractor.extractText(
                startPageIndex: 0,
                endPageIndex: 0,
                layoutText: true,
              );
        final pageTexts = <String>[];
        for (int index = 0; index < pageCount; index++) {
          final rawPageText = extractor.extractText(
            startPageIndex: index,
            endPageIndex: index,
            layoutText: true,
          );
          final normalizedPageText =
              StudyContentHeuristics.normalizeMultilineText(rawPageText);
          pageTexts.add(normalizedPageText);
        }
        final normalizedText =
            StudyContentHeuristics.normalizeMultilineText(rawText);
        final normalizedFirstPageText =
            StudyContentHeuristics.normalizeMultilineText(firstPageRawText);
        if (normalizedText.isEmpty) {
          return PdfExtractionResult(
            text: '',
            pageCount: pageCount,
            firstPageText: normalizedFirstPageText,
            pageTexts: pageTexts,
          );
        }
        return PdfExtractionResult(
          text: normalizedText,
          pageCount: pageCount,
          firstPageText: normalizedFirstPageText,
          pageTexts: pageTexts,
        );
      } finally {
        document.dispose();
      }
    } catch (_) {
      return null;
    }
  }
}
