import 'dart:async';
import 'dart:convert';

import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:http/http.dart' as http;

class IngestedSource {
  final GenerationInputType inputType;
  final String source;
  final String titleHint;
  final String transcript;
  final List<String> outline;
  final Map<String, String> metadata;
  final List<SourceCitation> citations;
  final List<SourceChunk> chunks;

  const IngestedSource({
    required this.inputType,
    required this.source,
    required this.titleHint,
    required this.transcript,
    this.outline = const <String>[],
    this.metadata = const <String, String>{},
    this.citations = const <SourceCitation>[],
    this.chunks = const <SourceChunk>[],
  });
}

class GatewayGenerationPayload {
  final String title;
  final String summary;
  final List<String> keyPoints;
  final String transcript;
  final Map<String, String> metadata;
  final List<SourceCitation> citations;
  /// When set by an AI gateway, this pre-built note body is used as-is.
  /// Otherwise GenerationService builds the body from the other fields.
  final String? noteBody;

  const GatewayGenerationPayload({
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.transcript,
    this.metadata = const <String, String>{},
    this.citations = const <SourceCitation>[],
    this.noteBody,
  });
}

abstract class GenerationGateway {
  Future<GatewayGenerationPayload> generate({
    required GenerationRequest request,
    required IngestedSource source,
  });
}

class BackendGenerationGateway implements GenerationGateway {
  final String endpoint;
  final http.Client _client;

  BackendGenerationGateway({
    required this.endpoint,
    http.Client? client,
  }) : _client = client ?? http.Client();

  bool get isConfigured => endpoint.trim().isNotEmpty;

  @override
  Future<GatewayGenerationPayload> generate({
    required GenerationRequest request,
    required IngestedSource source,
  }) async {
    if (!isConfigured) {
      throw const GenerationFailureException(
        'Remote generation gateway is not configured yet.',
      );
    }

    final uri = Uri.tryParse(endpoint.trim());
    if (uri == null) {
      throw const GenerationFailureException(
        'Remote generation endpoint is invalid.',
      );
    }

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: const <String, String>{
              'content-type': 'application/json',
              'accept': 'application/json',
            },
            body: jsonEncode(_buildPayload(request: request, source: source)),
          )
          .timeout(const Duration(seconds: 18));
    } on TimeoutException {
      throw const GenerationFailureException(
        'Remote generation timed out.',
      );
    } catch (_) {
      throw const GenerationFailureException(
        'Remote generation request failed.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GenerationFailureException(
        'Remote generation request failed (${response.statusCode}).',
      );
    }

    final Map<String, dynamic> resultMap;
    try {
      final decoded = jsonDecode(response.body);
      resultMap = _normalizeResultMap(decoded);
    } catch (_) {
      throw const GenerationFailureException(
        'Remote generation response was not valid JSON.',
      );
    }
    return GatewayGenerationPayload(
      title: _readRequiredString(
        resultMap,
        keys: const ['title', 'topic'],
        fallback: source.titleHint,
      ),
      summary: _readRequiredString(
        resultMap,
        keys: const ['summary', 'abstract'],
        fallback: '',
      ),
      keyPoints: _readStringList(
        resultMap['keyPoints'] ??
            resultMap['key_points'] ??
            resultMap['bullets'],
      ),
      transcript: _readRequiredString(
        resultMap,
        keys: const ['transcript', 'noteTranscript'],
        fallback: source.transcript,
      ),
      metadata: {
        ...source.metadata,
        ..._readStringMap(
          resultMap['sourceMetadata'] ?? resultMap['source_metadata'],
        ),
        if ((resultMap['model']?.toString().trim() ?? '').isNotEmpty)
          'Model': resultMap['model'].toString().trim(),
        if ((resultMap['pipelineVersion']?.toString().trim() ?? '').isNotEmpty)
          'Pipeline version': resultMap['pipelineVersion'].toString().trim(),
        if ((resultMap['pipeline_version']?.toString().trim() ?? '').isNotEmpty)
          'Pipeline version': resultMap['pipeline_version'].toString().trim(),
        'Pipeline': 'remote_generation_gateway',
      },
      citations: _readCitationList(
        resultMap['citations'] ?? resultMap['references'],
      ),
    );
  }

  Map<String, Object?> _buildPayload({
    required GenerationRequest request,
    required IngestedSource source,
  }) {
    return <String, Object?>{
      'schemaVersion': 1,
      'task': 'note',
      'request': <String, Object?>{
        'inputType': request.inputType.name,
        'sourceLabel': request.sourceLabel,
        'outputLanguage': request.outputLanguage,
        'url': request.url,
        'videoId': request.videoId,
        'fileName': request.fileName,
        'filePath': request.filePath,
      },
      'source': <String, Object?>{
        'titleHint': source.titleHint,
        'transcript': source.transcript,
        'outline': source.outline,
        'metadata': source.metadata,
        'citations': source.citations
            .map(
              (citation) => <String, String>{
                'label': citation.label,
                'snippet': citation.snippet,
              },
            )
            .toList(),
        'chunks': source.chunks
            .map(
              (chunk) => <String, String>{
                'id': chunk.id,
                'label': chunk.label,
                'text': chunk.text,
              },
            )
            .toList(),
      },
    };
  }

  Map<String, dynamic> _normalizeResultMap(Object? decoded) {
    if (decoded is Map<String, dynamic>) {
      final nested = decoded['result'];
      if (nested is Map) {
        return nested.cast<String, dynamic>();
      }
      return decoded;
    }
    if (decoded is Map) {
      final casted = decoded.cast<String, dynamic>();
      final nested = casted['result'];
      if (nested is Map) {
        return nested.cast<String, dynamic>();
      }
      return casted;
    }
    throw const GenerationFailureException(
      'Remote generation response was not valid JSON.',
    );
  }

  String _readRequiredString(
    Map<String, dynamic> map, {
    required List<String> keys,
    required String fallback,
  }) {
    for (final key in keys) {
      final value = map[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    if (fallback.trim().isNotEmpty) return fallback.trim();
    throw GenerationFailureException(
      'Remote generation response did not contain ${keys.first}.',
    );
  }

  List<String> _readStringList(Object? raw) {
    if (raw is List) {
      return raw
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const <String>[];
  }

  Map<String, String> _readStringMap(Object? raw) {
    if (raw is Map) {
      return raw.map(
        (key, value) => MapEntry(
          key.toString(),
          value.toString(),
        ),
      );
    }
    return const <String, String>{};
  }

  List<SourceCitation> _readCitationList(Object? raw) {
    if (raw is! List) return const <SourceCitation>[];
    return raw
        .whereType<Map>()
        .map((entry) {
          final map = entry.cast<String, dynamic>();
          return SourceCitation(
            label: map['label']?.toString() ?? 'Reference',
            snippet: map['snippet']?.toString() ?? '',
          );
        })
        .where((citation) => citation.snippet.trim().isNotEmpty)
        .toList();
  }
}
