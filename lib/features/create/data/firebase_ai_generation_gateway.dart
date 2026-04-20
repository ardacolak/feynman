import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/firebase_ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

typedef FirebaseAiRequestRunner = Future<FirebaseAiGatewayResponse> Function(
  FirebaseAiGatewayRequest request,
);

class FirebaseAiGatewayRequest {
  const FirebaseAiGatewayRequest({
    required this.model,
    required this.useVertexBackend,
    required this.location,
    required this.systemInstruction,
    required this.systemInstructionText,
    required this.prompt,
    required this.promptText,
    required this.generationConfig,
  });

  final String model;
  final bool useVertexBackend;
  final String location;
  final Content systemInstruction;
  final String systemInstructionText;
  final List<Content> prompt;
  final String promptText;
  final GenerationConfig generationConfig;
}

class FirebaseAiGatewayResponse {
  const FirebaseAiGatewayResponse({
    required this.text,
    this.promptTokenCount,
    this.candidatesTokenCount,
    this.totalTokenCount,
  });

  final String? text;
  final int? promptTokenCount;
  final int? candidatesTokenCount;
  final int? totalTokenCount;
}

class FirebaseAiGenerationGateway implements GenerationGateway {
  FirebaseAiGenerationGateway({
    required bool enabled,
    required String model,
    required bool useVertexBackend,
    required String location,
    FirebaseAiRequestRunner? requestRunner,
  })  : _enabled = enabled,
        _model = model.trim(),
        _useVertexBackend = useVertexBackend,
        _location = location.trim().isEmpty ? 'us-central1' : location.trim(),
        _requestRunner = requestRunner ?? _defaultRequestRunner,
        _usesCustomRequestRunner = requestRunner != null;

  factory FirebaseAiGenerationGateway.fromEnvironment() {
    return FirebaseAiGenerationGateway(
      enabled: const bool.fromEnvironment(
        'FIREBASE_AI_ENABLED',
        defaultValue: false,
      ),
      model: const String.fromEnvironment(
        'FIREBASE_AI_MODEL',
        defaultValue: AiDefaults.modelName,
      ),
      useVertexBackend: const String.fromEnvironment(
            'FIREBASE_AI_BACKEND',
            defaultValue: 'google',
          ).toLowerCase() ==
          'vertex',
      location: const String.fromEnvironment(
        'FIREBASE_AI_LOCATION',
        defaultValue: 'us-central1',
      ),
    );
  }

  final bool _enabled;
  final String _model;
  final bool _useVertexBackend;
  final String _location;
  final FirebaseAiRequestRunner _requestRunner;
  final bool _usesCustomRequestRunner;

  bool get isConfigured =>
      _enabled &&
      _model.isNotEmpty &&
      (_usesCustomRequestRunner || _isFirebaseReady());

  @override
  Future<GatewayGenerationPayload> generate({
    required GenerationRequest request,
    required IngestedSource source,
  }) async {
    if (!isConfigured) {
      throw const GenerationFailureException(
        'Firebase AI Logic is not configured yet.',
      );
    }

    final FirebaseAiGatewayResponse response;
    try {
      response = await _requestRunner(
        _buildGatewayRequest(
          request: request,
          source: source,
        ),
      );
    } on FirebaseAIException catch (error) {
      throw GenerationFailureException(
        'Firebase AI generation failed: ${error.message}',
      );
    } on FirebaseAISdkException catch (error) {
      throw GenerationFailureException(
        'Firebase AI SDK failed: ${error.message}',
      );
    } catch (_) {
      throw const GenerationFailureException(
        'Firebase AI generation request failed.',
      );
    }

    final resultMap = _decodeStructuredResponse(response.text);
    final keyPoints =
        _readStringList(resultMap['keyPoints']).take(4).toList(growable: false);

    return GatewayGenerationPayload(
      title: _readRequiredString(
        resultMap,
        key: 'title',
        fallback: source.titleHint,
      ),
      summary: _readRequiredString(
        resultMap,
        key: 'summary',
        fallback: source.transcript.trim().isEmpty
            ? 'Study-ready notes were generated from the provided source.'
            : '',
      ),
      keyPoints: keyPoints,
      transcript: source.transcript,
      metadata: {
        ...source.metadata,
        'Pipeline': 'firebase_ai_logic',
        'LLM provider': 'firebase_ai_logic',
        'LLM backend':
            _useVertexBackend ? 'vertex_ai_gemini_api' : 'gemini_developer_api',
        'LLM model': _model,
        if (response.promptTokenCount != null)
          'LLM prompt tokens': '${response.promptTokenCount}',
        if (response.candidatesTokenCount != null)
          'LLM output tokens': '${response.candidatesTokenCount}',
        if (response.totalTokenCount != null)
          'LLM total tokens': '${response.totalTokenCount}',
      },
      citations: source.citations,
    );
  }

  FirebaseAiGatewayRequest _buildGatewayRequest({
    required GenerationRequest request,
    required IngestedSource source,
  }) {
    return FirebaseAiGatewayRequest(
      model: _model,
      useVertexBackend: _useVertexBackend,
      location: _location,
      systemInstruction: Content.system(_systemInstruction),
      systemInstructionText: _systemInstruction,
      prompt: <Content>[
        Content.text(
          _buildPrompt(
            request: request,
            source: source,
          ),
        ),
      ],
      promptText: _buildPrompt(
        request: request,
        source: source,
      ),
      generationConfig: GenerationConfig(
        temperature: 0.4,
        maxOutputTokens: 512,
        responseMimeType: 'application/json',
        responseJsonSchema: _responseJsonSchema,
      ),
    );
  }

  Map<String, dynamic> _decodeStructuredResponse(String? text) {
    final normalized = _normalizeJsonText(text);
    if (normalized.isEmpty) {
      throw const GenerationFailureException(
        'Firebase AI returned an empty response.',
      );
    }

    final decoded = jsonDecode(normalized);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return decoded.cast<String, dynamic>();
    throw const GenerationFailureException(
      'Firebase AI response was not valid JSON.',
    );
  }

  String _normalizeJsonText(String? text) {
    final value = text?.trim() ?? '';
    if (value.isEmpty) return '';
    if (!value.startsWith('```')) return value;

    final lines = value.split('\n').toList();
    if (lines.isNotEmpty && lines.first.startsWith('```')) {
      lines.removeAt(0);
    }
    if (lines.isNotEmpty && lines.last.trim() == '```') {
      lines.removeLast();
    }
    return lines.join('\n').trim();
  }

  String _readRequiredString(
    Map<String, dynamic> resultMap, {
    required String key,
    required String fallback,
  }) {
    final value = resultMap[key]?.toString().trim() ?? '';
    if (value.isNotEmpty) return value;
    if (fallback.trim().isNotEmpty) return fallback.trim();
    throw GenerationFailureException(
      'Firebase AI response did not contain $key.',
    );
  }

  List<String> _readStringList(Object? raw) {
    if (raw is! List) return const <String>[];
    return raw
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  String _buildPrompt({
    required GenerationRequest request,
    required IngestedSource source,
  }) {
    final outputLanguage = generationLanguageInstruction(
      request.outputLanguage,
    );
    final metadata = source.metadata.entries
        .take(8)
        .map(
          (entry) => '- ${entry.key}: ${_truncate(entry.value, 120)}',
        )
        .join('\n');
    final outline = source.outline
        .take(6)
        .map((item) => '- ${_truncate(item, 140)}')
        .join('\n');
    final chunks = source.chunks
        .take(6)
        .map(
          (chunk) =>
              '- ${chunk.label}: ${_truncate(chunk.text.replaceAll('\n', ' '), 260)}',
        )
        .join('\n');
    final citations = source.citations
        .take(4)
        .map(
          (citation) =>
              '- ${citation.label}: ${_truncate(citation.snippet.replaceAll('\n', ' '), 180)}',
        )
        .join('\n');

    return [
      'Create grounded study notes from the provided source.',
      outputLanguage,
      'Use only the provided material. Do not invent facts, citations, metadata, or sources.',
      'Return a concise title, a compact summary, and 3 to 4 key points.',
      'If the source is incomplete, stay conservative and reflect only what is supported.',
      '',
      'Request context',
      '- Input type: ${request.inputType.name}',
      '- Source label: ${request.sourceLabel}',
      '- Title hint: ${source.titleHint}',
      '',
      'Source metadata',
      metadata.isEmpty ? '- None provided' : metadata,
      '',
      'Source outline',
      outline.isEmpty ? '- None provided' : outline,
      '',
      'Grounding chunks',
      chunks.isEmpty
          ? '- ${_truncate(source.transcript.replaceAll('\n', ' '), 800)}'
          : chunks,
      '',
      'Source citations',
      citations.isEmpty ? '- None provided' : citations,
    ].join('\n');
  }

  bool _isFirebaseReady() {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<FirebaseAiGatewayResponse> _defaultRequestRunner(
    FirebaseAiGatewayRequest request,
  ) async {
    final response = await FirebaseAiGateway().generateStructured(
      AiGatewayRequest(
        model: request.model,
        backend: request.useVertexBackend ? 'vertex' : 'google',
        location: request.location,
        systemInstruction: request.systemInstructionText,
        prompt: request.promptText,
        temperature: request.generationConfig.temperature ?? 0.4,
        maxOutputTokens: request.generationConfig.maxOutputTokens ?? 512,
        timeout: const Duration(seconds: 18),
        responseMimeType: request.generationConfig.responseMimeType,
        responseJsonSchema: request.generationConfig.responseJsonSchema,
      ),
    );
    return FirebaseAiGatewayResponse(
      text: response.text,
      promptTokenCount: response.promptTokenCount,
      candidatesTokenCount: response.candidatesTokenCount,
      totalTokenCount: response.totalTokenCount,
    );
  }

  static String _truncate(String value, int maxChars) {
    final normalized = value.trim();
    if (normalized.length <= maxChars) return normalized;
    return '${normalized.substring(0, maxChars - 3)}...';
  }

  static const String _systemInstruction =
      'You are a study assistant that produces grounded notes from source '
      'material. Keep outputs compact, accurate, and directly supported by '
      'the supplied content.';

  static const Map<String, Object?> _responseJsonSchema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'title': <String, Object?>{
        'type': 'string',
      },
      'summary': <String, Object?>{
        'type': 'string',
      },
      'keyPoints': <String, Object?>{
        'type': 'array',
        'items': <String, Object?>{
          'type': 'string',
        },
        'minItems': 3,
        'maxItems': 4,
      },
    },
    'required': <String>[
      'title',
      'summary',
      'keyPoints',
    ],
    'additionalProperties': false,
  };
}
