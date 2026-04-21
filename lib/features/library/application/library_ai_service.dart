import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/firebase_ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

enum LibraryAiChatRole { user, assistant }

class LibraryAiChatMessage {
  final LibraryAiChatRole role;
  final String text;

  const LibraryAiChatMessage({
    required this.role,
    required this.text,
  });
}

class AskNoteQuestionResult {
  final String answer;

  const AskNoteQuestionResult({
    required this.answer,
  });
}

class NoteTranslationPreview {
  final String title;
  final String summary;
  final List<String> keyPoints;
  final String editableBody;
  final String transcript;
  final String targetLanguageCode;
  final String targetLanguageLabel;

  const NoteTranslationPreview({
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.editableBody,
    required this.transcript,
    required this.targetLanguageCode,
    required this.targetLanguageLabel,
  });
}

class LibraryAiRequest {
  const LibraryAiRequest({
    required this.model,
    required this.useVertexBackend,
    required this.location,
    required this.systemInstruction,
    required this.prompt,
    required this.generationConfig,
  });

  final String model;
  final bool useVertexBackend;
  final String location;
  final String systemInstruction;
  final String prompt;
  final GenerationConfig generationConfig;
}

class LibraryAiResponse {
  const LibraryAiResponse({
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

typedef LibraryAiRequestRunner = Future<LibraryAiResponse> Function(
  LibraryAiRequest request,
);

@Deprecated(
  'Note-scoped learning generation should use AiOrchestrationService. This '
  'service remains for legacy Ask AI and translation screens until those are '
  'migrated.',
)
class LibraryAiService {
  LibraryAiService({
    required bool enabled,
    required String model,
    required bool useVertexBackend,
    required String location,
    LibraryAiRequestRunner? requestRunner,
  })  : _enabled = enabled,
        _model = model.trim(),
        _useVertexBackend = useVertexBackend,
        _location = location.trim().isEmpty ? 'us-central1' : location.trim(),
        _requestRunner = requestRunner ?? _defaultRequestRunner,
        _usesCustomRequestRunner = requestRunner != null;

  factory LibraryAiService.fromEnvironment({
    LibraryAiRequestRunner? requestRunner,
  }) {
    return LibraryAiService(
      enabled: AiDefaults.enabled,
      model: AiDefaults.modelName,
      useVertexBackend: const String.fromEnvironment(
            'FIREBASE_AI_BACKEND',
            defaultValue: 'google',
          ).toLowerCase() ==
          'vertex',
      location: const String.fromEnvironment(
        'FIREBASE_AI_LOCATION',
        defaultValue: 'us-central1',
      ),
      requestRunner: requestRunner,
    );
  }

  static final LibraryAiService instance = LibraryAiService.fromEnvironment();

  final bool _enabled;
  final String _model;
  final bool _useVertexBackend;
  final String _location;
  final LibraryAiRequestRunner _requestRunner;
  final bool _usesCustomRequestRunner;

  bool get isConfigured =>
      _enabled &&
      _model.isNotEmpty &&
      (_usesCustomRequestRunner || _isFirebaseReady());

  Future<AskNoteQuestionResult> askNoteQuestion({
    required LibraryWork note,
    required String question,
    List<LibraryAiChatMessage> history = const <LibraryAiChatMessage>[],
  }) async {
    final prompt = question.trim();
    if (prompt.isEmpty) {
      throw const GenerationFailureException('Question must not be empty.');
    }
    final payload = await _runJsonTask(
      systemInstruction: _askAiSystemInstruction,
      prompt: _buildAskAiPrompt(
        note: note,
        question: prompt,
        history: history,
      ),
      schema: _askAiSchema,
      maxOutputTokens: 600,
    );
    final answer = payload['answer']?.toString().trim() ?? '';
    if (answer.isEmpty) {
      throw const GenerationFailureException(
        'AI response did not contain an answer.',
      );
    }
    return AskNoteQuestionResult(answer: answer);
  }

  Future<NoteTranslationPreview> translateNote({
    required LibraryWork note,
    required String targetLanguageCode,
  }) async {
    final normalizedCode = normalizeGenerationLanguageCode(targetLanguageCode);
    if (normalizedCode == 'auto') {
      throw const GenerationFailureException(
        'Choose a specific target language.',
      );
    }
    final locale = LocaleController.instance.locale;
    final targetLabel =
        generationLanguageLabelForLocale(locale, normalizedCode).trim();
    final payload = await _runJsonTask(
      systemInstruction: _translationSystemInstruction,
      prompt: _buildTranslationPrompt(
        note: note,
        targetLanguageCode: normalizedCode,
        targetLanguageLabel: targetLabel,
      ),
      schema: _translationSchema,
      maxOutputTokens: 1200,
    );
    final translatedKeyPoints = _readStringList(payload['keyPoints']);
    return NoteTranslationPreview(
      title: _readRequiredString(payload, key: 'title'),
      summary: _readRequiredString(payload, key: 'summary'),
      keyPoints: translatedKeyPoints,
      editableBody: _readRequiredString(payload, key: 'editableBody'),
      transcript: _readRequiredString(payload, key: 'transcript'),
      targetLanguageCode: normalizedCode,
      targetLanguageLabel: targetLabel,
    );
  }

  Future<Map<String, dynamic>> _runJsonTask({
    required String systemInstruction,
    required String prompt,
    required Map<String, Object?> schema,
    required int maxOutputTokens,
  }) async {
    if (!isConfigured) {
      throw const GenerationFailureException(
        'Library AI is not configured for this build.',
      );
    }
    final response = await _requestRunner(
      LibraryAiRequest(
        model: _model,
        useVertexBackend: _useVertexBackend,
        location: _location,
        systemInstruction: systemInstruction,
        prompt: prompt,
        generationConfig: GenerationConfig(
          temperature: 0.25,
          maxOutputTokens: maxOutputTokens,
          responseMimeType: 'application/json',
          responseJsonSchema: schema,
        ),
      ),
    );
    final normalized = _normalizeJsonText(response.text);
    if (normalized.isEmpty) {
      throw const GenerationFailureException(
        'Library AI returned an empty response.',
      );
    }
    final decoded = jsonDecode(normalized);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return decoded.cast<String, dynamic>();
    throw const GenerationFailureException(
      'Library AI response was not valid JSON.',
    );
  }

  String _buildAskAiPrompt({
    required LibraryWork note,
    required String question,
    required List<LibraryAiChatMessage> history,
  }) {
    final historyLines = history
        .take(8)
        .map(
          (message) =>
              '- ${message.role == LibraryAiChatRole.user ? 'User' : 'Assistant'}: ${_truncate(message.text, 200)}',
        )
        .join('\n');
    return [
      'Answer the user using only the supplied note context.',
      'If the answer is not supported by the note, say that clearly.',
      '',
      'Question',
      question,
      '',
      if (historyLines.isNotEmpty) ...[
        'Recent chat history',
        historyLines,
        '',
      ],
      ..._noteContext(note),
    ].join('\n');
  }

  String _buildTranslationPrompt({
    required LibraryWork note,
    required String targetLanguageCode,
    required String targetLanguageLabel,
  }) {
    return [
      'Translate the supplied note into the target language.',
      generationLanguageInstruction(targetLanguageCode),
      'Preserve meaning, keep facts grounded, and avoid adding new information.',
      'If a field is empty, return an empty string for it.',
      '',
      'Target language',
      '- Code: $targetLanguageCode',
      '- Label: $targetLanguageLabel',
      '',
      ..._noteContext(note),
    ].join('\n');
  }

  List<String> _noteContext(LibraryWork note) {
    final metadata = note.sourceMetadata.entries
        .map((entry) => '- ${entry.key}: ${_truncate(entry.value, 140)}')
        .join('\n');
    final keyPoints =
        note.keyPoints.map((point) => '- ${_truncate(point, 140)}').join('\n');
    final citations = note.citations
        .map(
          (citation) =>
              '- ${citation.label}: ${_truncate(citation.snippet.replaceAll('\n', ' '), 180)}',
        )
        .join('\n');
    return <String>[
      'Note context',
      '- Title: ${note.title}',
      '- Source: ${note.source}',
      '- Folder ID: ${note.folderId}',
      '',
      'Summary',
      note.summary.trim().isEmpty ? '(empty)' : note.summary.trim(),
      '',
      'Key points',
      keyPoints.isEmpty ? '(empty)' : keyPoints,
      '',
      'Editable body',
      note.editableBody.trim().isEmpty ? '(empty)' : note.editableBody.trim(),
      '',
      'Transcript',
      note.transcript.trim().isEmpty ? '(empty)' : note.transcript.trim(),
      '',
      'Source metadata',
      metadata.isEmpty ? '(empty)' : metadata,
      '',
      'Citations',
      citations.isEmpty ? '(empty)' : citations,
    ];
  }

  bool _isFirebaseReady() {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<LibraryAiResponse> _defaultRequestRunner(
    LibraryAiRequest request,
  ) async {
    final response = await FirebaseAiGateway().generateStructured(
      AiGatewayRequest(
        model: request.model,
        backend: request.useVertexBackend ? 'vertex' : 'google',
        location: request.location,
        systemInstruction: request.systemInstruction,
        prompt: request.prompt,
        temperature: request.generationConfig.temperature ?? 0.25,
        maxOutputTokens: request.generationConfig.maxOutputTokens ?? 600,
        timeout: const Duration(seconds: 18),
        responseMimeType: request.generationConfig.responseMimeType,
        responseJsonSchema: request.generationConfig.responseJsonSchema,
      ),
    );
    return LibraryAiResponse(
      text: response.text,
      promptTokenCount: response.promptTokenCount,
      candidatesTokenCount: response.candidatesTokenCount,
      totalTokenCount: response.totalTokenCount,
    );
  }

  String _readRequiredString(Map<String, dynamic> payload,
      {required String key}) {
    final value = payload[key]?.toString().trim() ?? '';
    if (value.isNotEmpty) return value;
    throw GenerationFailureException(
        'Library AI response did not contain $key.');
  }

  List<String> _readStringList(Object? raw) {
    if (raw is! List) return const <String>[];
    return raw
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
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

  static String _truncate(String value, int maxChars) {
    final normalized = value.trim();
    if (normalized.length <= maxChars) return normalized;
    return '${normalized.substring(0, maxChars - 3)}...';
  }

  static const String _askAiSystemInstruction =
      'You are a study assistant answering questions about a single saved note. '
      'Stay grounded in the provided note. If the note does not support the '
      'answer, say so clearly and do not guess.';

  static const String _translationSystemInstruction =
      'You translate saved study notes into a target language while preserving '
      'meaning, structure, and factual accuracy. Do not add new information.';

  static const Map<String, Object?> _askAiSchema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'answer': <String, Object?>{
        'type': 'string',
      },
    },
    'required': <String>['answer'],
    'additionalProperties': false,
  };

  static const Map<String, Object?> _translationSchema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'title': <String, Object?>{'type': 'string'},
      'summary': <String, Object?>{'type': 'string'},
      'keyPoints': <String, Object?>{
        'type': 'array',
        'items': <String, Object?>{'type': 'string'},
      },
      'editableBody': <String, Object?>{'type': 'string'},
      'transcript': <String, Object?>{'type': 'string'},
    },
    'required': <String>[
      'title',
      'summary',
      'keyPoints',
      'editableBody',
      'transcript',
    ],
    'additionalProperties': false,
  };
}
