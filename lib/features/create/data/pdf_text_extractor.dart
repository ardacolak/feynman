import 'dart:typed_data';

import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfExtractionResult {
  final String text;
  final int pageCount;

  const PdfExtractionResult({
    required this.text,
    required this.pageCount,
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
        final rawText = PdfTextExtractor(document).extractText();
        final normalizedText = rawText.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (normalizedText.isEmpty) {
          return PdfExtractionResult(
            text: '',
            pageCount: pageCount,
          );
        }
        return PdfExtractionResult(
          text: normalizedText,
          pageCount: pageCount,
        );
      } finally {
        document.dispose();
      }
    } catch (_) {
      return null;
    }
  }
}
