import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/create/data/ai_repository_generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/data/source_ingestion.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/storage/generation_cache_key_factory.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';

class GenerationService {
  static const String createNoteTask = 'generate_note';

  GenerationService._({
    SourceIngestionRegistry? ingestionRegistry,
    GenerationGateway? localGateway,
    GenerationGateway? aiGateway,
    BackendGenerationGateway? backendGateway,
    StudyRepository? repository,
  })  : _ingestionRegistry = ingestionRegistry ?? _defaultIngestionRegistry,
        _localGateway = localGateway ?? const LocalGenerationGateway(),
        _aiGateway = aiGateway ?? AiRepositoryGenerationGateway(),
        _backendGateway = backendGateway ??
            BackendGenerationGateway(endpoint: _remoteEndpoint),
        _repository = repository ?? StudyRepository.instance;

  static const String _remoteEndpoint = String.fromEnvironment(
    'FEYNMAN_REMOTE_GENERATION_ENDPOINT',
  );

  static final GenerationService instance = GenerationService._();

  @visibleForTesting
  factory GenerationService.test({
    SourceIngestionRegistry? ingestionRegistry,
    GenerationGateway? localGateway,
    GenerationGateway? aiGateway,
    BackendGenerationGateway? backendGateway,
    StudyRepository? repository,
  }) {
    return GenerationService._(
      ingestionRegistry: ingestionRegistry,
      localGateway: localGateway,
      aiGateway: aiGateway,
      backendGateway: backendGateway,
      repository: repository,
    );
  }

  static final SourceIngestionRegistry _defaultIngestionRegistry =
      SourceIngestionRegistry(
    ingestors: <SourceIngestor>[
      const TextSourceIngestor(),
      PdfSourceIngestor(),
      YoutubeSourceIngestor(),
      const UploadedAudioSourceIngestor(),
      const RecordedAudioSourceIngestor(),
      const CapturedInputSourceIngestor(),
    ],
  );

  final SourceIngestionRegistry _ingestionRegistry;
  final GenerationGateway _localGateway;
  final GenerationGateway _aiGateway;
  final BackendGenerationGateway _backendGateway;
  final StudyRepository _repository;

  Future<GenerationResult> generate(GenerationRequest request) async {
    if (!AppEnvironment.shouldExposeCreateFlow(request.inputType)) {
      throw const GenerationFailureException(
        'This source type is not enabled in the current build.',
      );
    }

    final source = await _ingestionRegistry.ingest(request);
    final archivedSource = await _repository.upsertSourceArtifact(
      request: request,
      source: source,
    );
    final generationKey = GenerationCacheKeyFactory.buildGenerationKey(
      sourceHash: archivedSource.contentHash,
      task: createNoteTask,
      outputLanguage: request.outputLanguage,
      model: AiDefaults.modelName,
      promptVersion: AiDefaults.promptVersion,
    );
    final cached = await _repository.loadLatestGenerationForArtifact(
      archivedSource.id,
      generationKey: generationKey,
    );
    if (cached != null) {
      if (kDebugMode) {
        debugPrint(
          '[generation.cache] hit artifact=${archivedSource.id} generation=${cached.generationRecordId}',
        );
      }
      return cached.copyWith(sourceArtifactId: archivedSource.id);
    }
    final payload = await _generateAcrossGatewayChain(
      request: request,
      source: source,
    );
    final result = _result(
      source: source.source,
      title: payload.title,
      summary: payload.summary,
      keyPoints: payload.keyPoints,
      transcript: payload.transcript,
      sourceMetadata: payload.metadata,
      citations: payload.citations,
      sourceArtifactId: archivedSource.id,
      overrideNoteBody: payload.noteBody,
    );
    final archivedResult = await _repository.insertGenerationResult(
      sourceArtifactId: archivedSource.id,
      result: result,
      generationKey: generationKey,
    );
    return result.copyWith(
      sourceArtifactId: archivedSource.id,
      generationRecordId: archivedResult.id,
    );
  }

  Future<GatewayGenerationPayload> _generateAcrossGatewayChain({
    required GenerationRequest request,
    required IngestedSource source,
  }) async {
    final gateways = _buildGatewayChain(request);
    GenerationFailureException? lastFailure;

    for (int index = 0; index < gateways.length; index++) {
      final gateway = gateways[index];
      try {
        return await gateway.generate(
          request: request,
          source: source,
        );
      } on GenerationFailureException catch (error) {
        lastFailure = error;
        final hasAnotherGateway = index + 1 < gateways.length;
        if (!hasAnotherGateway) rethrow;
      }
    }

    throw lastFailure ??
        const GenerationFailureException('Note generation failed.');
  }

  List<GenerationGateway> _buildGatewayChain(GenerationRequest request) {
    if (request.backendPreference == GenerationBackendPreference.localOnly) {
      return <GenerationGateway>[_localGateway];
    }

    final chain = <GenerationGateway>[];

    void addGateway(GenerationGateway gateway) {
      if (chain.any((existing) => identical(existing, gateway))) return;
      chain.add(gateway);
    }

    // Remote backend takes priority when explicitly preferred and configured.
    if (request.backendPreference ==
            GenerationBackendPreference.remotePreferred &&
        _backendGateway.isConfigured) {
      addGateway(_backendGateway);
    }
    // AiRepository gateway is the primary AI path.
    addGateway(_aiGateway);
    // Remote backend only runs when explicitly preferred by the caller.
    if (request.backendPreference ==
            GenerationBackendPreference.remotePreferred &&
        _backendGateway.isConfigured) {
      addGateway(_backendGateway);
    }
    if (AppEnvironment.allowLocalGenerationFallback) {
      addGateway(_localGateway);
    } else if (chain.isEmpty) {
      addGateway(_localGateway);
    }

    return chain;
  }

  GenerationResult _result({
    required String source,
    required String title,
    required String summary,
    required List<String> keyPoints,
    required String transcript,
    required Map<String, String> sourceMetadata,
    required List<SourceCitation> citations,
    String? sourceArtifactId,
    String? overrideNoteBody,
  }) {
    final resolvedTranscript = transcript.trim().isEmpty
        ? 'Transcript not available.'
        : transcript.trim();
    final resolvedKeyPoints = keyPoints
        .map((point) => point.trim())
        .where((point) => point.isNotEmpty)
        .take(4)
        .toList();
    final resolvedMetadata = Map<String, String>.from(sourceMetadata)
      ..removeWhere((key, value) => key.trim().isEmpty || value.trim().isEmpty);
    final resolvedCitations = citations
        .where((citation) =>
            citation.label.trim().isNotEmpty &&
            citation.snippet.trim().isNotEmpty)
        .take(4)
        .toList();

    return GenerationResult(
      source: source,
      title: title,
      summary: summary,
      keyPoints: resolvedKeyPoints,
      transcript: resolvedTranscript,
      sourceMetadata: resolvedMetadata,
      citations: resolvedCitations,
      noteBody: (overrideNoteBody != null && overrideNoteBody.trim().isNotEmpty)
          ? overrideNoteBody.trim()
          : _buildNoteBody(
              title: title,
              source: source,
              summary: summary,
              keyPoints: resolvedKeyPoints,
              transcript: resolvedTranscript,
              sourceMetadata: resolvedMetadata,
              citations: resolvedCitations,
            ),
      sourceArtifactId: sourceArtifactId,
    );
  }

  static String _buildNoteBody({
    required String title,
    required String source,
    required String summary,
    required List<String> keyPoints,
    required String transcript,
    required Map<String, String> sourceMetadata,
    required List<SourceCitation> citations,
  }) {
    return [
      title,
      '',
      'Generated from: $source',
      '',
      'Summary',
      summary,
      '',
      'Key points',
      if (keyPoints.isEmpty)
        '- No key points extracted yet.'
      else
        ...keyPoints.map((point) => '- $point'),
      if (sourceMetadata.isNotEmpty) ...[
        '',
        'Source metadata',
        ...sourceMetadata.entries
            .map((entry) => '- ${entry.key}: ${entry.value}'),
      ],
      if (citations.isNotEmpty) ...[
        '',
        'Source references',
        ...citations
            .map((citation) => '- ${citation.label}: ${citation.snippet}'),
      ],
      '',
      'Transcript',
      transcript,
    ].join('\n');
  }
}

class LocalGenerationGateway implements GenerationGateway {
  const LocalGenerationGateway();

  @override
  Future<GatewayGenerationPayload> generate({
    required GenerationRequest request,
    required IngestedSource source,
  }) async {
    await Future<void>.delayed(_delayFor(request.inputType));

    switch (request.inputType) {
      case GenerationInputType.text:
        return _fromText(request, source);
      case GenerationInputType.pdf:
        return _fromPdf(request, source);
      case GenerationInputType.youtube:
        return _fromYoutube(request, source);
      case GenerationInputType.uploadedAudio:
        return _fromUploadedAudio(request, source);
      case GenerationInputType.recordedAudio:
        return _fromRecordedAudio(source);
      case GenerationInputType.capturedTextImage:
        return _fromCapturedInput(request, source);
    }
  }

  GatewayGenerationPayload _fromText(
    GenerationRequest request,
    IngestedSource source,
  ) {
    final language = _normalizedLanguage(request.outputLanguage);
    final transcript = source.transcript.trim();
    final summary = transcript.isEmpty
        ? 'A note-ready summary will be generated in $language.'
        : 'Generated in $language from your text: ${_excerpt(transcript, 22)}';
    return GatewayGenerationPayload(
      title: source.titleHint,
      summary: summary,
      keyPoints: source.outline,
      transcript: transcript,
      metadata: {
        ...source.metadata,
        'Pipeline': 'local_text_ingestion',
      },
      citations: source.citations,
    );
  }

  GatewayGenerationPayload _fromPdf(
    GenerationRequest request,
    IngestedSource source,
  ) {
    final language = _normalizedLanguage(request.outputLanguage);
    final title = source.titleHint;
    final summary = source.outline.isNotEmpty
        ? source.outline.first
        : 'A semantic summary was prepared from the uploaded PDF in $language mode.';
    return GatewayGenerationPayload(
      title: title,
      summary: summary,
      keyPoints: source.outline.take(4).toList(growable: false),
      transcript: source.transcript,
      noteBody: [
        title,
        '',
        'Summary',
        summary,
        '',
        'Key points',
        if (source.outline.isEmpty)
          '- No semantic highlights were extracted from the PDF yet.'
        else
          ...source.outline.take(4).map((point) => '- $point'),
        if (source.citations.isNotEmpty) ...[
          '',
          'Source excerpts',
          ...source.citations
              .map((citation) => '- ${citation.label}: ${citation.snippet}'),
        ],
        '',
        'Transcript',
        source.transcript,
      ].join('\n'),
      metadata: {
        ...source.metadata,
        'Pipeline': 'pdf_ingestion_scaffold',
      },
      citations: source.citations,
    );
  }

  GatewayGenerationPayload _fromYoutube(
    GenerationRequest request,
    IngestedSource source,
  ) {
    final language = _normalizedLanguage(request.outputLanguage);
    final title = source.titleHint;
    return GatewayGenerationPayload(
      title: title,
      summary:
          'This video explains $title with a structured overview in $language output.',
      keyPoints: source.outline,
      transcript: source.transcript,
      metadata: {
        ...source.metadata,
        'Pipeline': 'youtube_ingestion_scaffold',
      },
      citations: source.citations,
    );
  }

  GatewayGenerationPayload _fromUploadedAudio(
    GenerationRequest request,
    IngestedSource source,
  ) {
    final language = _normalizedLanguage(request.outputLanguage);
    final hasTranscript =
        source.metadata['Transcript source'] == 'whisper_local';
    return GatewayGenerationPayload(
      title: source.titleHint,
      summary: hasTranscript
          ? 'This uploaded recording was transcribed in $language mode and organized into study-ready notes.'
          : 'This audio was analyzed in $language mode and summarized into study-ready notes.',
      keyPoints: source.outline,
      transcript: source.transcript,
      metadata: {
        ...source.metadata,
        'Pipeline': hasTranscript
            ? 'audio_file_transcription'
            : 'audio_ingestion_scaffold',
      },
      citations: source.citations,
    );
  }

  GatewayGenerationPayload _fromRecordedAudio(IngestedSource source) {
    final transcript = source.transcript.trim();
    return GatewayGenerationPayload(
      title: source.titleHint,
      summary: transcript.isEmpty
          ? 'A recorded audio session was converted into a compact study note draft.'
          : 'Your spoken explanation was transcribed and organized into review-ready notes.',
      keyPoints: source.outline,
      transcript: transcript,
      metadata: {
        ...source.metadata,
        'Pipeline': 'recording_live_transcription',
      },
      citations: source.citations,
    );
  }

  GatewayGenerationPayload _fromCapturedInput(
    GenerationRequest request,
    IngestedSource source,
  ) {
    final text = request.text.trim();
    final hasImage = request.hasCapturedImage;
    final sourceContext = hasImage && text.isNotEmpty
        ? 'captured image and text'
        : hasImage
            ? 'captured image'
            : 'captured text';
    final summary = text.isNotEmpty
        ? 'The $sourceContext was converted into review-ready notes.'
        : 'The captured image was turned into a study note outline.';
    return GatewayGenerationPayload(
      title: source.titleHint,
      summary: summary,
      keyPoints: source.outline,
      transcript: source.transcript,
      metadata: {
        ...source.metadata,
        'Pipeline': request.hasCapturedImage
            ? 'camera_ocr_ingestion'
            : 'capture_ingestion_scaffold',
      },
      citations: source.citations,
    );
  }

  Duration _delayFor(GenerationInputType inputType) {
    switch (inputType) {
      case GenerationInputType.youtube:
        return const Duration(milliseconds: 260);
      case GenerationInputType.uploadedAudio:
        return const Duration(milliseconds: 220);
      case GenerationInputType.pdf:
      case GenerationInputType.text:
        return const Duration(milliseconds: 180);
      case GenerationInputType.recordedAudio:
      case GenerationInputType.capturedTextImage:
        return const Duration(milliseconds: 120);
    }
  }
}

String _normalizedLanguage(String language) {
  return generationLanguageLabelForLocale(
    LocaleController.instance.locale,
    language,
  );
}

String _excerpt(String text, int maxWords) {
  final words = text
      .split(RegExp(r'\s+'))
      .map((word) => word.replaceAll(RegExp(r'^[^\w]+|[^\w]+$'), ''))
      .where((word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) return 'No input text was provided.';
  final excerpt = words.take(maxWords).join(' ');
  return words.length > maxWords ? '$excerpt...' : excerpt;
}
