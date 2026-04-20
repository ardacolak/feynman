import 'dart:convert';
import 'dart:math' as math;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/firebase_ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/feynman/application/feynman_coach_service.dart';
import 'package:ogrenme_ui_clone/features/feynman/domain/feynman_models.dart';

typedef FeynmanCoachRequestRunner = Future<FeynmanCoachResponse> Function(
  FeynmanCoachRequest request,
);

class FeynmanCoachRequest {
  const FeynmanCoachRequest({
    required this.model,
    required this.useVertexBackend,
    required this.location,
    required this.systemInstruction,
    required this.prompt,
    required this.generationOptions,
  });

  final String model;
  final bool useVertexBackend;
  final String location;
  final String systemInstruction;
  final String prompt;
  final FeynmanCoachGenerationOptions generationOptions;
}

class FeynmanCoachGenerationOptions {
  const FeynmanCoachGenerationOptions({
    required this.temperature,
    required this.maxOutputTokens,
    required this.responseMimeType,
    required this.responseJsonSchema,
    this.timeout = AiDefaults.timeout,
  });

  final double temperature;
  final int maxOutputTokens;
  final String? responseMimeType;
  final Map<String, Object?>? responseJsonSchema;
  final Duration timeout;
}

class FeynmanCoachResponse {
  const FeynmanCoachResponse({
    required this.text,
  });

  final String? text;
}

class LiveFeynmanCoachService implements FeynmanCoachService {
  LiveFeynmanCoachService({
    required bool enabled,
    required String model,
    required bool useVertexBackend,
    required String location,
    FeynmanCoachRequestRunner? requestRunner,
    FeynmanCoachService? fallbackCoach,
  })  : _enabled = enabled,
        _model = model.trim(),
        _useVertexBackend = useVertexBackend,
        _location = location.trim().isEmpty ? 'us-central1' : location.trim(),
        _requestRunner = requestRunner ?? _defaultRequestRunner,
        _usesCustomRequestRunner = requestRunner != null,
        _fallbackCoach = fallbackCoach ?? DummyFeynmanCoachService.instance;

  factory LiveFeynmanCoachService.fromEnvironment({
    FeynmanCoachRequestRunner? requestRunner,
    FeynmanCoachService? fallbackCoach,
  }) {
    return LiveFeynmanCoachService(
      enabled: const bool.fromEnvironment(
        'FIREBASE_AI_ENABLED',
        defaultValue: false,
      ),
      model: const String.fromEnvironment(
        'FIREBASE_AI_MODEL',
        defaultValue: AiDefaults.defaultModelName,
      ),
      useVertexBackend: const String.fromEnvironment(
            'FIREBASE_AI_BACKEND',
            defaultValue: AiDefaults.defaultBackend,
          ).toLowerCase() ==
          'vertex',
      location: const String.fromEnvironment(
        'FIREBASE_AI_LOCATION',
        defaultValue: AiDefaults.defaultLocation,
      ),
      requestRunner: requestRunner,
      fallbackCoach: fallbackCoach,
    );
  }

  static final LiveFeynmanCoachService instance =
      LiveFeynmanCoachService.fromEnvironment();

  final bool _enabled;
  final String _model;
  final bool _useVertexBackend;
  final String _location;
  final FeynmanCoachRequestRunner _requestRunner;
  final bool _usesCustomRequestRunner;
  final FeynmanCoachService _fallbackCoach;

  bool get isConfigured =>
      _enabled &&
      _model.isNotEmpty &&
      (_usesCustomRequestRunner || _isFirebaseReady());

  @override
  List<FeynmanTopic> suggestedTopics() => _fallbackCoach.suggestedTopics();

  @override
  FeynmanTopic buildTopic(
    String rawTopic, {
    bool sourcedFromNotes = false,
  }) {
    return _fallbackCoach.buildTopic(
      rawTopic,
      sourcedFromNotes: sourcedFromNotes,
    );
  }

  @override
  Future<FeynmanAnalysis> analyzeFirstExplanation({
    required FeynmanTopic topic,
    required String explanation,
  }) async {
    if (!isConfigured) {
      return _fallbackCoach.analyzeFirstExplanation(
        topic: topic,
        explanation: explanation,
      );
    }

    return _runAnalysisTask(
      topic: topic,
      explanation: explanation,
      stageLabel: 'first pass',
    );
  }

  @override
  Future<FeynmanSessionRecord> finalizeSession({
    required FeynmanTopic topic,
    required String firstExplanation,
    required String rewrittenExplanation,
    required FeynmanAnalysis initialAnalysis,
  }) async {
    if (!isConfigured) {
      return _fallbackCoach.finalizeSession(
        topic: topic,
        firstExplanation: firstExplanation,
        rewrittenExplanation: rewrittenExplanation,
        initialAnalysis: initialAnalysis,
      );
    }

    final finalAnalysis = await _runAnalysisTask(
      topic: topic,
      explanation: rewrittenExplanation,
      stageLabel: 'rewrite',
    );
    final completionPayload = await _runJsonTask(
      systemInstruction: _completionSystemInstruction,
      prompt: _buildCompletionPrompt(
        topic: topic,
        firstExplanation: firstExplanation,
        rewrittenExplanation: rewrittenExplanation,
        initialAnalysis: initialAnalysis,
        finalAnalysis: finalAnalysis,
      ),
      schema: _completionSchema,
      maxOutputTokens: 700,
    );

    final strengths = _readStringList(completionPayload['strengths']);
    final finalImprovementAreas =
        _readStringList(completionPayload['finalImprovementAreas']);
    final reviewDueDate = DateTime.now().add(const Duration(days: 2));
    final streakDays = 3 +
        ((finalAnalysis.clarityScore > initialAnalysis.clarityScore) ? 1 : 0);
    final weeklyGoalProgress = math.min(
      4,
      2 +
          (finalAnalysis.simplicityScore >= initialAnalysis.simplicityScore
              ? 1
              : 0) +
          (finalAnalysis.hasExample ? 1 : 0),
    );

    return FeynmanSessionRecord(
      topicId: topic.id,
      topicTitle: topic.title,
      userFirstExplanation: firstExplanation.trim(),
      detectedGaps: initialAnalysis.detectedGaps,
      clarityScore: finalAnalysis.clarityScore,
      simplicityScore: finalAnalysis.simplicityScore,
      technicalTermCount: finalAnalysis.technicalTermCount,
      rewrittenExplanation: rewrittenExplanation.trim(),
      finalSummary: _readRequiredString(
        completionPayload,
        key: 'finalSummary',
        fallback: _fallbackSummary(topic: topic, text: rewrittenExplanation),
      ),
      completedAt: DateTime.now(),
      streakImpact:
          finalAnalysis.clarityScore >= initialAnalysis.clarityScore ? 1 : 0,
      reviewDueDate: reviewDueDate,
      strengths: (strengths.isEmpty ? finalAnalysis.wins : strengths)
          .take(3)
          .toList(growable: false),
      finalImprovementAreas: (finalImprovementAreas.isEmpty
              ? _fallbackImprovementAreas(finalAnalysis)
              : finalImprovementAreas)
          .take(3)
          .toList(growable: false),
      gamification: FeynmanGamificationSnapshot(
        streakDays: streakDays,
        weeklyGoalProgress: weeklyGoalProgress,
        weeklyGoalTarget: 4,
        achievements: _buildAchievements(
          initialAnalysis: initialAnalysis,
          finalAnalysis: finalAnalysis,
        ),
        reviewSuggestion: _readRequiredString(
          completionPayload,
          key: 'reviewSuggestion',
          fallback:
              'Konuyu ${reviewDueDate.day}/${reviewDueDate.month} tarihinde bir kez daha kisa cumlelerle tekrar et.',
        ),
      ),
    );
  }

  @override
  String rewriteHintForGap(FeynmanGap gap) {
    final hint = gap.rewriteHint.trim();
    if (hint.isNotEmpty) return hint;
    return _fallbackCoach.rewriteHintForGap(gap);
  }

  Future<FeynmanAnalysis> _runAnalysisTask({
    required FeynmanTopic topic,
    required String explanation,
    required String stageLabel,
  }) async {
    final payload = await _runJsonTask(
      systemInstruction: _analysisSystemInstruction,
      prompt: _buildAnalysisPrompt(
        topic: topic,
        explanation: explanation,
        stageLabel: stageLabel,
      ),
      schema: _analysisSchema,
      maxOutputTokens: 900,
    );
    final detectedGaps = _readGaps(payload['detectedGaps']);
    final technicalTermCount = _readInt(
      payload,
      key: 'technicalTermCount',
      fallback: detectedGaps.length,
    );
    final hardSentenceCount = _readInt(
      payload,
      key: 'hardSentenceCount',
      fallback: 0,
    );

    return FeynmanAnalysis(
      simplicityScore: _readInt(
        payload,
        key: 'simplicityScore',
        fallback: 68,
        min: 0,
        max: 100,
      ),
      clarityScore: _readInt(
        payload,
        key: 'clarityScore',
        fallback: 70,
        min: 0,
        max: 100,
      ),
      technicalTermCount: technicalTermCount,
      hardSentenceCount: hardSentenceCount,
      missingPointCount: _readInt(
        payload,
        key: 'missingPointCount',
        fallback: detectedGaps.length,
      ),
      hasTechnicalWarning: _readBool(
        payload,
        key: 'hasTechnicalWarning',
        fallback: technicalTermCount >= 3,
      ),
      hasHardSentenceWarning: _readBool(
        payload,
        key: 'hasHardSentenceWarning',
        fallback: hardSentenceCount > 0,
      ),
      hasExample: _readBool(
        payload,
        key: 'hasExample',
        fallback: false,
      ),
      hasCauseEffect: _readBool(
        payload,
        key: 'hasCauseEffect',
        fallback: false,
      ),
      coachMessage: _readRequiredString(
        payload,
        key: 'coachMessage',
        fallback:
            'Aciklamani biraz daha sade ve neden-sonuc odakli yaparsan daha net olur.',
      ),
      wins: _readStringList(payload['wins']).take(3).toList(growable: false),
      detectedGaps: detectedGaps.take(4).toList(growable: false),
    );
  }

  Future<Map<String, dynamic>> _runJsonTask({
    required String systemInstruction,
    required String prompt,
    required Map<String, Object?> schema,
    required int maxOutputTokens,
  }) async {
    final response = await _requestRunner(
      FeynmanCoachRequest(
        model: _model,
        useVertexBackend: _useVertexBackend,
        location: _location,
        systemInstruction: systemInstruction,
        prompt: prompt,
        generationOptions: FeynmanCoachGenerationOptions(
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
        'Feynman coach returned an empty response.',
      );
    }
    final decoded = jsonDecode(normalized);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return decoded.cast<String, dynamic>();
    throw const GenerationFailureException(
      'Feynman coach response was not valid JSON.',
    );
  }

  String _buildAnalysisPrompt({
    required FeynmanTopic topic,
    required String explanation,
    required String stageLabel,
  }) {
    return [
      'Evaluate how well the explanation teaches a curious beginner.',
      'Stay grounded in the supplied topic and explanation only.',
      'Focus on clarity, simplicity, examples, cause-and-effect, and missing steps.',
      '',
      'Topic',
      '- Title: ${topic.title}',
      '- Description: ${topic.description}',
      '- Stage: $stageLabel',
      '',
      'Explanation',
      explanation.trim(),
    ].join('\n');
  }

  String _buildCompletionPrompt({
    required FeynmanTopic topic,
    required String firstExplanation,
    required String rewrittenExplanation,
    required FeynmanAnalysis initialAnalysis,
    required FeynmanAnalysis finalAnalysis,
  }) {
    return [
      'Compare the original explanation with the rewrite.',
      'Summarize how the learner improved and what to review next.',
      '',
      'Topic',
      '- Title: ${topic.title}',
      '',
      'Original explanation',
      firstExplanation.trim(),
      '',
      'Rewrite',
      rewrittenExplanation.trim(),
      '',
      'Initial scores',
      '- Simplicity: ${initialAnalysis.simplicityScore}',
      '- Clarity: ${initialAnalysis.clarityScore}',
      '- Gaps: ${initialAnalysis.detectedGaps.length}',
      '',
      'Final scores',
      '- Simplicity: ${finalAnalysis.simplicityScore}',
      '- Clarity: ${finalAnalysis.clarityScore}',
      '- Gaps: ${finalAnalysis.detectedGaps.length}',
    ].join('\n');
  }

  List<FeynmanGap> _readGaps(Object? raw) {
    if (raw is! List) return const <FeynmanGap>[];
    return raw
        .whereType<Map>()
        .map((entry) => entry.cast<String, dynamic>())
        .map(
          (gap) => FeynmanGap(
            id: _readRequiredString(
              gap,
              key: 'id',
              fallback: _slugify(
                _readRequiredString(
                  gap,
                  key: 'title',
                  fallback: 'gap',
                ),
              ),
            ),
            title: _readRequiredString(
              gap,
              key: 'title',
              fallback: 'Bir adim daha netlestir',
            ),
            detail: _readRequiredString(
              gap,
              key: 'detail',
              fallback: 'Bu noktayi biraz daha somutlastir.',
            ),
            actionLabel: _readRequiredString(
              gap,
              key: 'actionLabel',
              fallback: 'Tekrar yaz',
            ),
            rewriteHint: _readRequiredString(
              gap,
              key: 'rewriteHint',
              fallback: 'Bu bolumu daha sade bir cumleyle yeniden kur.',
            ),
          ),
        )
        .toList(growable: false);
  }

  List<FeynmanAchievement> _buildAchievements({
    required FeynmanAnalysis initialAnalysis,
    required FeynmanAnalysis finalAnalysis,
  }) {
    return <FeynmanAchievement>[
      const FeynmanAchievement(
        id: 'first_feynman',
        title: 'Ilk Feynman tamamlandi',
        detail: 'Bir konuyu kendi cumlelerinle sade bir akisa soktun.',
        icon: Icons.workspace_premium_rounded,
      ),
      if (finalAnalysis.clarityScore >= initialAnalysis.clarityScore + 8)
        const FeynmanAchievement(
          id: 'clearer_story',
          title: 'Daha acik anlattin',
          detail: 'Yeni versiyonun takip etmesi daha kolay gorunuyor.',
          icon: Icons.auto_awesome_rounded,
        ),
      if (finalAnalysis.simplicityScore >= initialAnalysis.simplicityScore + 8)
        const FeynmanAchievement(
          id: 'simpler_words',
          title: 'Daha sade dil kullandin',
          detail: 'Teknik agirligi azaltip temel fikri one cikardin.',
          icon: Icons.lightbulb_outline_rounded,
        ),
    ];
  }

  List<String> _fallbackImprovementAreas(FeynmanAnalysis finalAnalysis) {
    if (finalAnalysis.detectedGaps.isNotEmpty) {
      return finalAnalysis.detectedGaps
          .map((gap) => gap.detail)
          .take(3)
          .toList(growable: false);
    }
    return const <String>[
      'Iki gun sonra ayni konuyu bir kez daha kisa cumlelerle anlat.',
    ];
  }

  String _fallbackSummary({
    required FeynmanTopic topic,
    required String text,
  }) {
    final sentences = text
        .split(RegExp(r'[.!?\n]+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .take(2)
        .toList(growable: false);
    if (sentences.isEmpty) {
      return '${topic.title} artik daha sade bir anlatimla ozetleniyor.';
    }
    final joined = sentences.join('. ');
    return joined.length <= 220 ? joined : '${joined.substring(0, 217)}...';
  }

  String _readRequiredString(
    Map<String, dynamic> payload, {
    required String key,
    required String fallback,
  }) {
    final value = payload[key]?.toString().trim() ?? '';
    if (value.isNotEmpty) return value;
    return fallback;
  }

  int _readInt(
    Map<String, dynamic> payload, {
    required String key,
    required int fallback,
    int min = 0,
    int max = 999,
  }) {
    final raw = payload[key];
    final parsed = switch (raw) {
      int value => value,
      num value => value.round(),
      String value => int.tryParse(value.trim()),
      _ => null,
    };
    return (parsed ?? fallback).clamp(min, max);
  }

  bool _readBool(
    Map<String, dynamic> payload, {
    required String key,
    required bool fallback,
  }) {
    final raw = payload[key];
    return switch (raw) {
      bool value => value,
      String value when value.trim().toLowerCase() == 'true' => true,
      String value when value.trim().toLowerCase() == 'false' => false,
      _ => fallback,
    };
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

  bool _isFirebaseReady() {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<FeynmanCoachResponse> _defaultRequestRunner(
    FeynmanCoachRequest request,
  ) async {
    final response = await FirebaseAiGateway().generateStructured(
      AiGatewayRequest(
        model: request.model,
        backend: request.useVertexBackend ? 'vertex' : 'google',
        location: request.location,
        systemInstruction: request.systemInstruction,
        prompt: request.prompt,
        temperature: request.generationOptions.temperature,
        maxOutputTokens: request.generationOptions.maxOutputTokens,
        timeout: request.generationOptions.timeout,
        responseMimeType: request.generationOptions.responseMimeType,
        responseJsonSchema: request.generationOptions.responseJsonSchema,
      ),
    );
    return FeynmanCoachResponse(text: response.text);
  }

  static String _slugify(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  static const String _analysisSystemInstruction =
      'You are a supportive Feynman coach. Evaluate whether the learner can '
      'explain a topic in simple language for a beginner. Keep feedback kind, '
      'specific, and practical.';

  static const String _completionSystemInstruction =
      'You are a supportive Feynman coach. Compare the learner first draft and '
      'rewrite, then summarize progress and the next review step.';

  static const Map<String, Object?> _analysisSchema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'simplicityScore': <String, Object?>{'type': 'integer'},
      'clarityScore': <String, Object?>{'type': 'integer'},
      'technicalTermCount': <String, Object?>{'type': 'integer'},
      'hardSentenceCount': <String, Object?>{'type': 'integer'},
      'missingPointCount': <String, Object?>{'type': 'integer'},
      'hasTechnicalWarning': <String, Object?>{'type': 'boolean'},
      'hasHardSentenceWarning': <String, Object?>{'type': 'boolean'},
      'hasExample': <String, Object?>{'type': 'boolean'},
      'hasCauseEffect': <String, Object?>{'type': 'boolean'},
      'coachMessage': <String, Object?>{'type': 'string'},
      'wins': <String, Object?>{
        'type': 'array',
        'items': <String, Object?>{'type': 'string'},
        'maxItems': 3,
      },
      'detectedGaps': <String, Object?>{
        'type': 'array',
        'items': <String, Object?>{
          'type': 'object',
          'properties': <String, Object?>{
            'id': <String, Object?>{'type': 'string'},
            'title': <String, Object?>{'type': 'string'},
            'detail': <String, Object?>{'type': 'string'},
            'actionLabel': <String, Object?>{'type': 'string'},
            'rewriteHint': <String, Object?>{'type': 'string'},
          },
          'required': <String>[
            'title',
            'detail',
            'actionLabel',
            'rewriteHint',
          ],
          'additionalProperties': false,
        },
        'maxItems': 4,
      },
    },
    'required': <String>[
      'simplicityScore',
      'clarityScore',
      'technicalTermCount',
      'hardSentenceCount',
      'missingPointCount',
      'hasTechnicalWarning',
      'hasHardSentenceWarning',
      'hasExample',
      'hasCauseEffect',
      'coachMessage',
      'wins',
      'detectedGaps',
    ],
    'additionalProperties': false,
  };

  static const Map<String, Object?> _completionSchema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'finalSummary': <String, Object?>{'type': 'string'},
      'strengths': <String, Object?>{
        'type': 'array',
        'items': <String, Object?>{'type': 'string'},
        'maxItems': 3,
      },
      'finalImprovementAreas': <String, Object?>{
        'type': 'array',
        'items': <String, Object?>{'type': 'string'},
        'maxItems': 3,
      },
      'reviewSuggestion': <String, Object?>{'type': 'string'},
    },
    'required': <String>[
      'finalSummary',
      'strengths',
      'finalImprovementAreas',
      'reviewSuggestion',
    ],
    'additionalProperties': false,
  };
}
