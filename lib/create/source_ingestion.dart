import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:ogrenme_ui_clone/create/generation_gateway.dart';
import 'package:ogrenme_ui_clone/create/generation_language.dart';
import 'package:ogrenme_ui_clone/create/generation_models.dart';
import 'package:ogrenme_ui_clone/create/pdf_text_extractor.dart';
import 'package:ogrenme_ui_clone/create/youtube_transcript_client.dart';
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
    final titleHint = _headlineFromSlug(
      fileName.replaceAll(RegExp(r'\.[^.]+$'), ''),
      fallback: 'Generated Topic from PDF',
    );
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
    final transcript = extractedText.isNotEmpty
        ? extractedText
        : [
            'PDF ingestion scaffold initialized.',
            'File name: $fileName',
            'Page estimate: $pageLabel',
            'File size: $sizeLabel',
            if ((request.filePath ?? '').trim().isNotEmpty)
              'Local path captured for future extractor.',
          ].join('\n');
    final extractedMode =
        extractedText.isNotEmpty ? 'live_pdf_text' : 'metadata_only';

    return IngestedSource(
      inputType: request.inputType,
      source: request.sourceLabel,
      titleHint: titleHint,
      transcript: transcript,
      outline: extractedText.isNotEmpty
          ? _sentenceHighlights(
              extractedText,
              fallbacks: const [
                'PDF text extracted successfully',
                'Document sections were condensed into review points',
                'Source-grounded note blocks are ready for generation',
              ],
            )
          : [
              'PDF file metadata captured for extraction',
              'Document sections will be chunked into note-sized passages',
              'Source-grounded summaries can be attached to each chunk',
            ],
      metadata: {
        'Language': _normalizedLanguage(request.outputLanguage),
        'File': fileName,
        'Pages': pageLabel,
        'Size': sizeLabel,
        'Extraction': extractedMode,
        if ((request.filePath ?? '').trim().isNotEmpty)
          'Local path': request.filePath!.trim(),
      },
      citations: extractedText.isNotEmpty
          ? _buildPdfCitations(
              fileName: fileName,
              extractedText: extractedText,
              pageLabel: pageLabel,
            )
          : [
              SourceCitation(
                label: fileName,
                snippet:
                    'PDF source registered for ingestion. $pageLabel, $sizeLabel.',
              ),
            ],
      chunks: extractedText.isNotEmpty
          ? _buildChunksFromText(
              extractedText,
              labelPrefix: 'PDF chunk',
              idPrefix: 'pdf_chunk',
            )
          : [
              SourceChunk(
                id: 'pdf_chunk_metadata',
                label: 'PDF metadata',
                text: transcript,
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
    if (AppEnvironment.shouldRequireGroundedIngestion(request.inputType) &&
        transcriptResult == null) {
      throw const TranscriptUnavailableException();
    }
    final transcript = transcriptResult?.transcript ??
        [
          'YouTube ingestion scaffold initialized.',
          'Video ID: $videoId',
          'Language: $normalizedLanguage',
          if (url.isNotEmpty) 'Source URL: $url',
          'Transcript chunks will be attached here once backend extraction is active.',
        ].join('\n');
    final resolvedLanguage = transcriptResult == null
        ? normalizedLanguage
        : '${transcriptResult.languageName} (${transcriptResult.languageCode})';
    final transcriptSource =
        transcriptResult == null ? 'scaffold_fallback' : 'live_caption_fetch';
    return IngestedSource(
      inputType: request.inputType,
      source: request.sourceLabel,
      titleHint: titleHint,
      transcript: transcript,
      outline: transcriptResult == null
          ? const [
              'Video transcript segmented into teachable units',
              'Main concepts aligned with the lecture flow',
              'Review prompts prepared from transcript evidence',
            ]
          : _sentenceHighlights(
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
        if (transcriptResult != null)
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
        ...?transcriptResult?.citations,
        if (transcriptResult == null)
          const SourceCitation(
            label: 'Transcript status',
            snippet:
                'Transcript capture scaffold ready for backend extraction.',
          ),
      ],
      chunks: transcriptResult == null
          ? _buildChunksFromText(
              transcript,
              labelPrefix: 'Transcript chunk',
              idPrefix: 'youtube_chunk',
            )
          : _buildChunksFromCitations(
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
    if (AppEnvironment.isReleaseBuild && transcript.isEmpty) {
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
    if (AppEnvironment.isReleaseBuild && transcript.isEmpty) {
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

List<SourceCitation> _buildPdfCitations({
  required String fileName,
  required String extractedText,
  required String pageLabel,
}) {
  final words = _words(extractedText);
  final snippets = <SourceCitation>[
    SourceCitation(
      label: fileName,
      snippet: 'PDF text extracted successfully from $pageLabel.',
    ),
  ];
  if (words.isNotEmpty) {
    snippets.add(
      SourceCitation(
        label: 'Opening excerpt',
        snippet: _excerpt(extractedText, 18),
      ),
    );
  }
  if (words.length > 30) {
    snippets.add(
      SourceCitation(
        label: 'Mid-document excerpt',
        snippet: words.skip(words.length ~/ 3).take(18).join(' '),
      ),
    );
  }
  return snippets;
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
