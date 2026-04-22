import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:ogrenme_ui_clone/features/create/data/long_document_study_pipeline.dart';
import 'package:ogrenme_ui_clone/app/text/study_content_heuristics.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/data/pdf_text_extractor.dart';
import 'package:ogrenme_ui_clone/features/create/data/youtube_transcript_client.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

abstract class SourceIngestor {
  bool canIngest(GenerationRequest request);

  Future<IngestedSource> ingest(GenerationRequest request);
}

class SourceIngestionRegistry {
  final List<SourceIngestor> ingestors;

  const SourceIngestionRegistry({
    required this.ingestors,
  });

  Future<IngestedSource> ingest(GenerationRequest request) async {
    for (final ingestor in ingestors) {
      if (ingestor.canIngest(request)) {
        return ingestor.ingest(request);
      }
    }
    throw GenerationFailureException(
      'No source ingestor found for ${request.inputType.name}.',
    );
  }
}

class TextSourceIngestor implements SourceIngestor {
  const TextSourceIngestor();

  @override
  bool canIngest(GenerationRequest request) =>
      request.inputType == GenerationInputType.text;

  @override
  Future<IngestedSource> ingest(GenerationRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final text = request.text.trim();
    return IngestedSource(
      inputType: request.inputType,
      source: request.sourceLabel,
      titleHint: _headlineFromText(
        text,
        fallback: 'Generated Topic from Text',
      ),
      transcript: text,
      outline: _sentenceHighlights(
        text,
        fallbacks: const [
          'Main concept extracted from the text',
          'Supporting detail grouped into note sections',
          'Review-ready explanation prepared for recall',
        ],
      ),
      metadata: {
        'Language': _normalizedLanguage(request.outputLanguage),
        'Input': 'Text',
      },
      citations: text.isEmpty
          ? const <SourceCitation>[]
          : [
              SourceCitation(
                label: 'Input excerpt',
                snippet: _excerpt(text, 18),
              ),
            ],
      chunks: _buildChunksFromText(
        text.isEmpty ? 'No input text was provided.' : text,
        labelPrefix: 'Text chunk',
        idPrefix: 'text_chunk',
      ),
    );
  }
}

class PdfSourceIngestor implements SourceIngestor {
  PdfSourceIngestor({
    PdfTextExtractionService? textExtractor,
  }) : _textExtractor =
            textExtractor ?? const SyncfusionPdfTextExtractionService();

  final PdfTextExtractionService _textExtractor;

  @override
  bool canIngest(GenerationRequest request) =>
      request.inputType == GenerationInputType.pdf;

  @override
  Future<IngestedSource> ingest(GenerationRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final fileName = request.fileName?.trim() ?? 'document.pdf';
    final extracted = request.fileBytes == null
        ? null
        : await _textExtractor.extract(bytes: request.fileBytes!);
    final resolvedPageCount = request.pageCount ?? extracted?.pageCount;
    final pageLabel = resolvedPageCount == null
        ? 'Unknown pages'
        : '$resolvedPageCount pages';
    final sizeLabel = request.fileSizeBytes == null
        ? 'Unknown size'
        : _formatMb(request.fileSizeBytes!);
    final extractedText = extracted?.text.trim() ?? '';
    if (request.fileBytes != null && extractedText.isEmpty) {
      throw const GenerationFailureException(
        'We could not extract text from this PDF. Try a text-based PDF export.',
      );
    }
    if (AppEnvironment.shouldRequireGroundedIngestion(request.inputType)) {
      if (request.fileBytes == null || request.fileBytes!.isEmpty) {
        throw const GenerationFailureException(
          'Upload the PDF file itself so text can be extracted.',
        );
      }
      if (extractedText.isEmpty) {
        throw const GenerationFailureException(
          'We could not extract text from this PDF. Try a text-based PDF export.',
        );
      }
    }
    final extractedMode =
        extractedText.isNotEmpty ? 'live_pdf_text' : 'metadata_only';
    final semanticContent = extractedText.isNotEmpty
        ? _buildPdfSemanticContent(
            extractedText: extractedText,
            firstPageText: extracted?.firstPageText ?? '',
            pageCount: resolvedPageCount,
            pageTexts: extracted?.pageTexts ?? const <String>[],
          )
        : const _PdfSemanticContent.fallback();

    return IngestedSource(
      inputType: request.inputType,
      source: request.sourceLabel,
      titleHint: semanticContent.titleHint,
      transcript: semanticContent.transcript,
      outline: semanticContent.outline,
      metadata: {
        'Language': _normalizedLanguage(request.outputLanguage),
        'File': fileName,
        'Pages': pageLabel,
        'Size': sizeLabel,
        'Extraction': extractedMode,
        ...semanticContent.metadata,
        if ((request.filePath ?? '').trim().isNotEmpty)
          'Local path': request.filePath!.trim(),
      },
      citations: extractedText.isNotEmpty
          ? semanticContent.citations
          : [
              const SourceCitation(
                label: 'PDF source',
                snippet: 'PDF source registered for extraction.',
              ),
            ],
      chunks: extractedText.isNotEmpty
          ? semanticContent.chunks
          : [
              const SourceChunk(
                id: 'pdf_chunk_metadata',
                label: 'PDF metadata',
                text: 'PDF source registered for extraction. '
                    'Text extraction is not available for this document yet.',
              ),
            ],
    );
  }
}

class YoutubeSourceIngestor implements SourceIngestor {
  YoutubeSourceIngestor({
    YoutubeTranscriptClient? transcriptClient,
  }) : _transcriptClient =
            transcriptClient ?? const YoutubeExplodeTranscriptClient();

  final YoutubeTranscriptClient _transcriptClient;

  @override
  bool canIngest(GenerationRequest request) =>
      request.inputType == GenerationInputType.youtube;

  @override
  Future<IngestedSource> ingest(GenerationRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 160));
    final videoId = request.videoId?.trim() ?? '';
    final lower = videoId.toLowerCase();
    if (lower.contains('notranscript')) {
      throw const TranscriptUnavailableException();
    }
    if (lower.contains('fail')) {
      throw const GenerationFailureException(
        'Video analysis failed. Please try again.',
      );
    }

    final titleHint = _headlineFromSlug(
      videoId,
      fallback: 'Introduction to Neural Networks',
    );
    final normalizedLanguage = _normalizedLanguage(request.outputLanguage);
    final url = request.url?.trim() ?? '';
    final preferredLanguageCode = _languageCodeFor(request.outputLanguage);
    final transcriptResult = await _transcriptClient.fetchTranscript(
      videoId: videoId,
      preferredLanguageCode: preferredLanguageCode,
    );
    if (transcriptResult == null) {
      throw const TranscriptUnavailableException();
    }
    final transcript = transcriptResult.transcript;
    final resolvedLanguage =
        '${transcriptResult.languageName} (${transcriptResult.languageCode})';
    const transcriptSource = 'live_caption_fetch';
    return IngestedSource(
      inputType: request.inputType,
      source: request.sourceLabel,
      titleHint: titleHint,
      transcript: transcript,
      outline: _sentenceHighlights(
        transcript,
        fallbacks: const [
          'Transcript fetched from closed captions',
          'Lecture flow converted into review bullets',
          'Source-grounded explanation is ready for note generation',
        ],
      ),
      metadata: {
        'Language': normalizedLanguage,
        'Transcript language': resolvedLanguage,
        'Transcript source': transcriptSource,
        'Video ID': videoId,
        'Caption type':
            transcriptResult.autoGenerated ? 'auto_generated' : 'manual',
        if (url.isNotEmpty) 'URL': url,
      },
      citations: [
        if (url.isNotEmpty)
          SourceCitation(
            label: 'YouTube source',
            snippet: url,
          ),
        ...transcriptResult.citations,
      ],
      chunks: _buildChunksFromCitations(
        citations: transcriptResult.citations,
        fallbackText: transcript,
        labelPrefix: 'Transcript chunk',
        idPrefix: 'youtube_chunk',
      ),
    );
  }
}

class UploadedAudioSourceIngestor implements SourceIngestor {
  const UploadedAudioSourceIngestor();

  @override
  bool canIngest(GenerationRequest request) =>
      request.inputType == GenerationInputType.uploadedAudio;

  @override
  Future<IngestedSource> ingest(GenerationRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 110));
    final fileName = request.fileName?.trim() ?? 'audio';
    final lower = fileName.toLowerCase();
    if (lower.contains('fail_upload')) {
      throw const GenerationFailureException(
        'Audio upload failed. Please try again.',
      );
    }
    if (lower.contains('fail_ai')) {
      throw const GenerationFailureException('Topic generation failed.');
    }

    final duration = request.audioDuration == null
        ? null
        : _formatDuration(request.audioDuration!);
    final transcript = request.text.trim();
    if (transcript.isEmpty || _isUnavailableTranscription(transcript)) {
      throw const GenerationFailureException(
        'Uploaded audio transcription is not configured in this build.',
      );
    }
    final titleHint = transcript.isEmpty
        ? _headlineFromSlug(
            fileName.replaceAll(RegExp(r'\.[^.]+$'), ''),
            fallback: 'Uploaded Audio Study Note',
          )
        : _headlineFromText(
            transcript,
            fallback: 'Uploaded Audio Study Note',
          );
    return IngestedSource(
      inputType: request.inputType,
      source: request.sourceLabel,
      titleHint: titleHint,
      transcript: transcript.isEmpty
          ? [
              'Uploaded audio file captured.',
              'File: $fileName',
              if (duration != null) 'Duration: $duration',
              'Language: ${_normalizedLanguage(request.outputLanguage)}',
            ].join('\n')
          : transcript,
      outline: _sentenceHighlights(
        transcript,
        fallbacks: const [
          'Audio file was transcribed on device',
          'Key teaching moments were condensed into study bullets',
          'The uploaded recording is ready for note review',
        ],
      ),
      metadata: {
        'Language': _normalizedLanguage(request.outputLanguage),
        'File': fileName,
        if (duration != null) 'Duration': duration,
        'Transcript source':
            transcript.isEmpty ? 'file_pending_transcription' : 'whisper_local',
      },
      citations: transcript.isEmpty
          ? [
              SourceCitation(
                label: fileName,
                snippet: duration == null
                    ? 'Uploaded audio source captured on device.'
                    : 'Uploaded audio source captured on device. Duration: $duration.',
              ),
            ]
          : [
              SourceCitation(
                label: fileName,
                snippet: _excerpt(transcript, 18),
              ),
            ],
      chunks: _buildChunksFromText(
        transcript.isEmpty
            ? [
                'Uploaded audio source',
                fileName,
                if (duration != null) duration,
              ].join(' ')
            : transcript,
        labelPrefix: 'Audio chunk',
        idPrefix: 'audio_chunk',
      ),
    );
  }
}

class RecordedAudioSourceIngestor implements SourceIngestor {
  const RecordedAudioSourceIngestor();

  @override
  bool canIngest(GenerationRequest request) =>
      request.inputType == GenerationInputType.recordedAudio;

  @override
  Future<IngestedSource> ingest(GenerationRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final duration = request.audioDuration == null
        ? '00:00'
        : _formatDuration(request.audioDuration!);
    final transcript = request.text.trim();
    if (transcript.isEmpty) {
      throw const GenerationFailureException(
        'Record audio needs a live transcript before notes can be generated.',
      );
    }
    final titleHint = transcript.isEmpty
        ? 'Recorded Audio Study Note'
        : _headlineFromText(
            transcript,
            fallback: 'Recorded Audio Study Note',
          );
    return IngestedSource(
      inputType: request.inputType,
      source: request.sourceLabel,
      titleHint: titleHint,
      transcript:
          transcript.isEmpty ? 'Recorded audio length: $duration' : transcript,
      outline: _sentenceHighlights(
        transcript,
        fallbacks: const [
          'Recording session captured',
          'Key ideas organized for later review',
          'Transcript-ready note created from the audio',
        ],
      ),
      metadata: {
        'Duration': duration,
        'Transcript source': transcript.isEmpty ? 'duration_only' : 'live_stt',
      },
      citations: [
        SourceCitation(
          label: 'Recorder',
          snippet: transcript.isEmpty
              ? 'Recorded audio session captured inside the app.'
              : _excerpt(transcript, 18),
        ),
      ],
      chunks: _buildChunksFromText(
        transcript.isEmpty ? 'Recorded audio length: $duration' : transcript,
        labelPrefix: 'Recording chunk',
        idPrefix: 'recording_chunk',
      ),
    );
  }
}

class CapturedInputSourceIngestor implements SourceIngestor {
  const CapturedInputSourceIngestor();

  @override
  bool canIngest(GenerationRequest request) =>
      request.inputType == GenerationInputType.capturedTextImage;

  @override
  Future<IngestedSource> ingest(GenerationRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final text = request.text.trim();
    if (text.isEmpty) {
      throw const GenerationFailureException(
        'Capture an image with readable text or enter text manually first.',
      );
    }
    final titleHint = text.isEmpty
        ? 'Captured Image Notes'
        : _headlineFromText(text, fallback: 'Captured Notes');
    return IngestedSource(
      inputType: request.inputType,
      source: request.sourceLabel,
      titleHint: titleHint,
      transcript: text.isEmpty
          ? 'Image capture completed. OCR-ready note draft created.'
          : text,
      outline: _sentenceHighlights(
        text,
        fallbacks: const [
          'Key facts extracted from the captured source',
          'The material was grouped into simpler explanations',
          'A note draft was prepared for follow-up study',
        ],
      ),
      metadata: {
        'Image captured': request.hasCapturedImage ? 'Yes' : 'No',
        'Capture source':
            request.hasCapturedImage ? 'camera_ocr' : 'manual_text',
        if ((request.fileName ?? '').trim().isNotEmpty)
          'Image file': request.fileName!.trim(),
      },
      citations: [
        if (text.isNotEmpty)
          SourceCitation(
            label: 'Captured excerpt',
            snippet: _excerpt(text, 16),
          ),
      ],
      chunks: _buildChunksFromText(
        text.isEmpty
            ? 'Image capture completed. OCR-ready note draft created.'
            : text,
        labelPrefix: 'Capture chunk',
        idPrefix: 'capture_chunk',
      ),
    );
  }
}

class _PdfSemanticContent {
  const _PdfSemanticContent({
    required this.titleHint,
    required this.transcript,
    required this.outline,
    required this.citations,
    required this.chunks,
    this.metadata = const <String, String>{},
  });

  const _PdfSemanticContent.fallback()
      : titleHint = 'Generated Topic from PDF',
        transcript = 'No extractable PDF text was available.',
        outline = const <String>[
          'PDF text extraction is required for semantic note generation.',
        ],
        citations = const <SourceCitation>[
          SourceCitation(
            label: 'PDF source',
            snippet: 'No extractable PDF text was available.',
          ),
        ],
        chunks = const <SourceChunk>[
          SourceChunk(
            id: 'pdf_chunk_1',
            label: 'PDF extraction status',
            text: 'No extractable PDF text was available.',
          ),
        ],
        metadata = const <String, String>{};

  final String titleHint;
  final String transcript;
  final List<String> outline;
  final List<SourceCitation> citations;
  final List<SourceChunk> chunks;
  final Map<String, String> metadata;
}

_PdfSemanticContent _buildPdfSemanticContent({
  required String extractedText,
  required String firstPageText,
  required int? pageCount,
  required List<String> pageTexts,
}) {
  final normalizedText =
      StudyContentHeuristics.normalizeMultilineText(extractedText);
  final normalizedFirstPage =
      StudyContentHeuristics.normalizeMultilineText(firstPageText);
  final repeatedPageLineCounts = _pageLineFrequencies(
    pageTexts.isEmpty ? <String>[normalizedText] : pageTexts,
  );
  final titleHint = _extractPdfTitleCandidate(normalizedFirstPage) ??
      StudyContentHeuristics.resolveTopicTitle(
        noteBody: normalizedFirstPage,
        transcript: normalizedText,
        fallback: 'Generated Topic from PDF',
      );
  final abstractText = _extractPdfAbstract(normalizedText);
  final cleanedTranscript = _cleanPdfExtractedText(
    normalizedText,
    titleHint: titleHint,
    repeatedPageLineCounts: repeatedPageLineCounts,
  );
  final transcript =
      cleanedTranscript.trim().isEmpty ? normalizedText : cleanedTranscript;
  final profile = StudyContentHeuristics.buildContentProfile(
    title: titleHint,
    summary: abstractText,
    noteBody: transcript,
    transcript: normalizedText,
    sourceKind: 'pdf',
  );
  final outline = profile.highlights.isNotEmpty
      ? profile.highlights.take(5).toList(growable: false)
      : StudyContentHeuristics.buildSemanticHighlights(
          transcript,
          preferredLeadText: abstractText,
          maxItems: 4,
        );
  final citations = _buildSemanticPdfCitations(
    titleHint: titleHint,
    transcript: transcript,
    abstractText: abstractText,
    profile: profile,
  );
  final chunks = _buildSemanticPdfChunks(
    transcript: transcript,
    abstractText: abstractText,
    profile: profile,
    pageCount: pageCount,
    pageTexts: pageTexts
        .map((pageText) => _cleanPdfExtractedText(
              pageText,
              titleHint: titleHint,
              repeatedPageLineCounts: repeatedPageLineCounts,
            ))
        .toList(growable: false),
  );
  final synthesis = LongDocumentStudyPipeline.buildSynthesis(
    titleHint: titleHint,
    transcript: transcript,
    profile: profile,
    chunks: chunks,
    abstractText: abstractText,
  );
  final metadata = LongDocumentStudyPipeline.metadataFor(
    synthesis: synthesis,
    chunks: chunks,
  );
  final resolvedOutline = _dedupeOutlineLines(
    <String>[
      if (synthesis.globalSummary.trim().isNotEmpty) synthesis.globalSummary,
      ...outline,
      ...synthesis.sectionMap.map(_sectionMapIdea),
      ...synthesis.learningGoals,
    ],
  );

  return _PdfSemanticContent(
    titleHint: titleHint,
    transcript: transcript,
    outline: resolvedOutline.isEmpty
        ? const <String>[
            'PDF text extracted successfully.',
            'The document content was prepared for semantic note generation.',
          ]
        : resolvedOutline.take(5).toList(growable: false),
    citations: citations,
    chunks: chunks,
    metadata: metadata,
  );
}

List<String> _dedupeOutlineLines(Iterable<String> input) {
  final output = <String>[];
  for (final item in input) {
    final normalized = StudyContentHeuristics.normalizeInlineText(item);
    if (normalized.isEmpty ||
        StudyContentHeuristics.looksLikeMetadataLine(normalized) ||
        output.any(
          (existing) => StudyContentHeuristics.areSemanticallySimilar(
            existing,
            normalized,
          ),
        )) {
      continue;
    }
    output.add(normalized);
    if (output.length == 6) break;
  }
  return output;
}

String _sectionMapIdea(String line) {
  final separator = line.indexOf(':');
  if (separator < 0 || separator + 1 >= line.length) return line;
  return line.substring(separator + 1).trim();
}

String? _extractPdfTitleCandidate(String firstPageText) {
  if (firstPageText.trim().isEmpty) return null;
  final lines = StudyContentHeuristics.normalizeMultilineText(firstPageText)
      .split('\n')
      .map(StudyContentHeuristics.normalizeInlineText)
      .where((line) => line.isNotEmpty)
      .take(18)
      .toList(growable: false);
  final candidates = <String>[];
  for (final line in lines) {
    final lower = line.toLowerCase();
    if (_isPdfAbstractMarker(lower) || _isPdfSectionStart(lower)) {
      break;
    }
    if (StudyContentHeuristics.looksLikeMetadataLine(line) ||
        _isPdfNoiseHeading(lower) ||
        !_isMeaningfulPdfTitleLine(line)) {
      continue;
    }
    candidates.add(line);
    if (candidates.length == 2) break;
  }
  if (candidates.isEmpty) return null;
  final combined = candidates.length > 1
      ? '${candidates.first} ${candidates[1]}'
      : candidates.first;
  final resolved = candidates.length > 1 &&
          !StudyContentHeuristics.looksLikeGarbageTitle(combined)
      ? combined
      : candidates.first;
  final normalized =
      StudyContentHeuristics.normalizeInlineText(resolved).trim();
  return StudyContentHeuristics.looksLikeGarbageTitle(normalized)
      ? null
      : normalized;
}

String? _extractPdfAbstract(String text) {
  if (text.trim().isEmpty) return null;
  final match = RegExp(
    r'(^|\n)(abstract|summary|ozet|oz)\s*[:\-]?\s*',
    caseSensitive: false,
    multiLine: true,
  ).firstMatch(text);
  if (match != null) {
    final tail = text.substring(match.end).trimLeft();
    final stop = RegExp(
      r'(^|\n)(keywords?|index terms|anahtar kelimeler|1(\.\d+)?\s+introduction|introduction|1(\.\d+)?\s+giris|giris)\b',
      caseSensitive: false,
      multiLine: true,
    ).firstMatch(tail);
    final abstractText =
        (stop == null ? tail : tail.substring(0, stop.start)).trim();
    final normalized = StudyContentHeuristics.normalizeInlineText(abstractText);
    if (normalized.length >= 80 &&
        !StudyContentHeuristics.looksLikeMetadataLine(normalized)) {
      return normalized;
    }
  }

  final openingSentences = StudyContentHeuristics.buildSemanticHighlights(
    text,
    maxItems: 2,
  );
  if (openingSentences.isEmpty) return null;
  return openingSentences.join(' ');
}

String _cleanPdfExtractedText(
  String text, {
  required String titleHint,
  Map<String, int> repeatedPageLineCounts = const <String, int>{},
}) {
  final normalized = StudyContentHeuristics.normalizeMultilineText(text);
  if (normalized.isEmpty) return normalized;
  final output = <String>[];
  final seen = <String>{};
  var reachedTerminalSection = false;
  for (final rawLine in normalized.split('\n')) {
    final line = StudyContentHeuristics.normalizeInlineText(rawLine);
    final repeatedPageCount =
        repeatedPageLineCounts[line.toLowerCase().trim()] ?? 0;
    if (line.isEmpty ||
        StudyContentHeuristics.looksLikeMetadataLine(line) ||
        _shouldDropRepeatedPdfBoilerplate(
          line,
          repeatedPageCount: repeatedPageCount,
        )) {
      continue;
    }
    final lower = line.toLowerCase();
    if (_isPdfTerminalSection(lower)) {
      reachedTerminalSection = true;
    }
    if (reachedTerminalSection) {
      continue;
    }
    if (_isPdfNoiseHeading(lower)) continue;
    final fingerprint = lower.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (fingerprint == titleHint.toLowerCase()) {
      if (seen.add('title::$fingerprint')) {
        output.add(titleHint);
      }
      continue;
    }
    if (!seen.add(fingerprint)) continue;
    output.add(line);
  }
  return output.join('\n').trim();
}

Map<String, int> _pageLineFrequencies(List<String> pageTexts) {
  final counts = <String, int>{};
  for (final pageText in pageTexts) {
    final seenOnPage = <String>{};
    for (final rawLine
        in StudyContentHeuristics.normalizeMultilineText(pageText)
            .split('\n')) {
      final line = StudyContentHeuristics.normalizeInlineText(rawLine)
          .toLowerCase()
          .trim();
      if (line.isEmpty) continue;
      seenOnPage.add(line);
    }
    for (final line in seenOnPage) {
      counts.update(line, (value) => value + 1, ifAbsent: () => 1);
    }
  }
  return counts;
}

bool _shouldDropRepeatedPdfBoilerplate(
  String line, {
  required int repeatedPageCount,
}) {
  if (repeatedPageCount < 2) return false;
  final normalized = StudyContentHeuristics.normalizeInlineText(line);
  final lower = normalized.toLowerCase();
  final wordCount =
      normalized.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).length;
  if (_isPdfAbstractMarker(lower) || _isPdfSectionStart(lower)) {
    return false;
  }
  if (StudyContentHeuristics.looksLikeMetadataLine(normalized)) {
    return true;
  }
  if (RegExp(
    r'\b(journal|university|universitesi|universite|faculty|department|institute|issn|doi|volume|issue|pages?|received|accepted|published|available online|correspondence)\b',
    caseSensitive: false,
  ).hasMatch(normalized)) {
    return true;
  }
  if (repeatedPageCount >= 3 &&
      normalized.length <= 160 &&
      wordCount >= 3 &&
      wordCount <= 18 &&
      !_isMeaningfulPdfTitleLine(normalized)) {
    return true;
  }
  if (repeatedPageCount >= 3 &&
      normalized.length <= 140 &&
      wordCount <= 14 &&
      !RegExp(r'[.!?]$').hasMatch(normalized)) {
    return true;
  }
  return false;
}

List<SourceCitation> _buildSemanticPdfCitations({
  required String titleHint,
  required String transcript,
  required String? abstractText,
  required StudyContentProfile profile,
}) {
  final citations = <SourceCitation>[];
  if (!StudyContentHeuristics.looksLikeGarbageTitle(titleHint)) {
    citations.add(
      SourceCitation(
        label: 'Detected title',
        snippet: titleHint,
      ),
    );
  }
  if ((abstractText ?? '').trim().isNotEmpty) {
    citations.add(
      SourceCitation(
        label: 'Abstract excerpt',
        snippet: _excerpt(abstractText!, 28),
      ),
    );
  }
  if (profile.problem.isNotEmpty) {
    citations.add(
      SourceCitation(
        label: 'Problem focus',
        snippet: _excerpt(profile.problem, 26),
      ),
    );
  }
  if (profile.proposedApproach.isNotEmpty) {
    citations.add(
      SourceCitation(
        label: 'Proposed approach',
        snippet: _excerpt(profile.proposedApproach, 26),
      ),
    );
  }
  if (profile.performanceEvaluation.isNotEmpty) {
    citations.add(
      SourceCitation(
        label: 'Evaluation',
        snippet: _excerpt(profile.performanceEvaluation, 24),
      ),
    );
  }
  final transcriptWords = _words(transcript);
  if (transcriptWords.isNotEmpty) {
    citations.add(
      SourceCitation(
        label: 'Opening excerpt',
        snippet: _excerpt(transcript, 28),
      ),
    );
  }
  if (transcriptWords.length > 60) {
    citations.add(
      SourceCitation(
        label: 'Later excerpt',
        snippet: transcriptWords
            .skip(transcriptWords.length ~/ 3)
            .take(28)
            .join(' '),
      ),
    );
  }
  return citations;
}

List<SourceChunk> _buildSemanticPdfChunks({
  required String transcript,
  required String? abstractText,
  required StudyContentProfile profile,
  required int? pageCount,
  required List<String> pageTexts,
}) {
  return LongDocumentStudyPipeline.buildPdfChunks(
    transcript: transcript,
    profile: profile,
    abstractText: abstractText,
    pageCount: pageCount,
    pageTexts: pageTexts,
  );
}

bool _isMeaningfulPdfTitleLine(String line) {
  final normalized = StudyContentHeuristics.normalizeInlineText(line);
  if (StudyContentHeuristics.looksLikeGarbageTitle(normalized)) return false;
  if (normalized.length < 12 || normalized.length > 160) return false;
  if (RegExp(r'[.!?]$').hasMatch(normalized) &&
      normalized.split(' ').length > 12) {
    return false;
  }
  return true;
}

bool _isPdfAbstractMarker(String lower) {
  return lower.startsWith('abstract') ||
      lower.startsWith('summary') ||
      lower.startsWith('ozet') ||
      lower == 'oz';
}

bool _isPdfSectionStart(String lower) {
  return RegExp(
    r'^(1(\.\d+)?\s+)?(introduction|giris)\b',
    caseSensitive: false,
  ).hasMatch(lower);
}

bool _isPdfNoiseHeading(String lower) {
  return RegExp(
    r'^(keywords?|index terms|anahtar kelimeler|figure|fig\.|table)\b',
    caseSensitive: false,
  ).hasMatch(lower);
}

bool _isPdfTerminalSection(String lower) {
  return RegExp(
    r'^(references|bibliography|acknowledg|appendix)\b',
    caseSensitive: false,
  ).hasMatch(lower);
}

bool _isUnavailableTranscription(String transcript) {
  final normalized = transcript.trim().toLowerCase();
  return normalized == 'transcription is unavailable in this build.';
}

String _headlineFromText(String text, {required String fallback}) {
  final normalized = text.trim();
  if (normalized.isEmpty) return fallback;

  final firstSentence = normalized.split(RegExp(r'[.!?]\s+')).first.trim();
  final words = _words(firstSentence);
  if (words.length >= 4) return _headline(words.take(6).join(' '));

  final allWords = _words(normalized);
  if (allWords.length >= 4) return _headline(allWords.take(6).join(' '));

  return fallback;
}

String _headlineFromSlug(String value, {required String fallback}) {
  final words = _words(
    value.replaceAll(RegExp(r'[_-]+'), ' ').replaceAll(RegExp(r'\s+'), ' '),
  );
  if (words.isEmpty) return fallback;
  return _headline(words.take(6).join(' '));
}

String _headline(String value) {
  return value.split(' ').where((part) => part.isNotEmpty).map((part) {
    final lower = part.toLowerCase();
    return '${lower[0].toUpperCase()}${lower.substring(1)}';
  }).join(' ');
}

List<String> _words(String value) {
  return value
      .split(RegExp(r'\s+'))
      .map((word) => word.replaceAll(RegExp(r'^[^\w]+|[^\w]+$'), ''))
      .where((word) => word.isNotEmpty)
      .toList();
}

List<String> _sentenceHighlights(
  String text, {
  required List<String> fallbacks,
}) {
  final normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (normalized.isEmpty) return fallbacks;

  final sentences = normalized
      .split(RegExp(r'(?<=[.!?])\s+'))
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .map((part) => _clip(part, 88))
      .toList();
  if (sentences.isEmpty) return fallbacks;
  return sentences.take(3).toList();
}

String _excerpt(String text, int maxWords) {
  final words = _words(text);
  if (words.isEmpty) return 'No input text was provided.';
  final excerpt = words.take(maxWords).join(' ');
  return words.length > maxWords ? '$excerpt...' : excerpt;
}

String _clip(String text, int maxLength) {
  if (text.length <= maxLength) return text;
  return '${text.substring(0, maxLength - 3).trimRight()}...';
}

String _normalizedLanguage(String language) {
  return generationLanguageLabelForLocale(
    LocaleController.instance.locale,
    language,
  );
}

String? _languageCodeFor(String language) {
  final code = normalizeGenerationLanguageCode(language);
  return code == 'auto' ? null : code;
}

String _formatDuration(Duration duration) {
  final minutes = duration.inSeconds ~/ 60;
  final seconds = duration.inSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

String _formatMb(int bytes) {
  final mb = bytes / (1024 * 1024);
  return '${mb.toStringAsFixed(mb >= 10 ? 0 : 1)} MB';
}

List<SourceChunk> _buildChunksFromCitations({
  required List<SourceCitation> citations,
  required String fallbackText,
  required String labelPrefix,
  required String idPrefix,
}) {
  if (citations.isEmpty) {
    return _buildChunksFromText(
      fallbackText,
      labelPrefix: labelPrefix,
      idPrefix: idPrefix,
    );
  }

  return citations
      .where((citation) => citation.snippet.trim().isNotEmpty)
      .take(6)
      .toList()
      .asMap()
      .entries
      .map(
        (entry) => SourceChunk(
          id: '${idPrefix}_${entry.key + 1}',
          label: entry.value.label,
          text: entry.value.snippet,
        ),
      )
      .toList();
}

List<SourceChunk> _buildChunksFromText(
  String text, {
  required String labelPrefix,
  required String idPrefix,
  int chunkWordSize = 90,
}) {
  final words = _words(text);
  if (words.isEmpty) {
    return [
      SourceChunk(
        id: '${idPrefix}_1',
        label: '$labelPrefix 1',
        text: text.trim().isEmpty ? 'No content available.' : text.trim(),
      ),
    ];
  }

  final chunks = <SourceChunk>[];
  for (int start = 0; start < words.length; start += chunkWordSize) {
    final slice = words.skip(start).take(chunkWordSize).join(' ');
    final index = chunks.length + 1;
    chunks.add(
      SourceChunk(
        id: '${idPrefix}_$index',
        label: '$labelPrefix $index',
        text: slice,
      ),
    );
  }
  return chunks;
}
