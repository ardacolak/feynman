import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/monitoring/ai_cost_guard_monitor.dart';
import 'package:ogrenme_ui_clone/app/monitoring/ai_usage_monitor.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/app/security/ai/ai_request_guard.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_cache_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_remote_config_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway_factory.dart';
import 'package:ogrenme_ui_clone/features/ai/data/models/feynman_evaluation_model.dart';
import 'package:ogrenme_ui_clone/features/ai/data/models/feynman_output_model.dart';
import 'package:ogrenme_ui_clone/features/ai/data/models/flashcard_payload_model.dart';
import 'package:ogrenme_ui_clone/features/ai/data/models/generated_note_model.dart';
import 'package:ogrenme_ui_clone/features/ai/data/models/quiz_payload_model.dart';
import 'package:ogrenme_ui_clone/features/ai/data/models/summary_payload_model.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/quiz_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/services/ai_policy_service.dart';

class AiRepositoryImpl implements AiRepository {
  AiRepositoryImpl({
    AiRemoteConfigDatasource? remoteConfigDatasource,
    AiGateway? gateway,
    AiGatewayFactory? gatewayFactory,
    AiCacheDatasource? cacheDatasource,
    AiPolicyService? policyService,
    AiPromptRegistry? promptRegistry,
    AiRequestGuard? requestGuard,
    AiUsageMonitor? usageMonitor,
    AiCostGuardMonitor? costGuardMonitor,
  })  : _remoteConfigDatasource =
            remoteConfigDatasource ?? AiRemoteConfigDatasource.instance,
        _gatewayOverride = gateway,
        _gatewayFactory = gatewayFactory ?? const AiGatewayFactory(),
        _cacheDatasource = cacheDatasource ?? AiCacheDatasource.instance,
        _policyService = policyService ?? AiPolicyService(),
        _promptRegistry = promptRegistry ?? const AiPromptRegistry(),
        _requestGuard = requestGuard ?? const AiRequestGuard(),
        _usageMonitor = usageMonitor ?? const AiUsageMonitor(),
        _costGuardMonitor = costGuardMonitor ?? const AiCostGuardMonitor();

  static final AiRepositoryImpl instance = AiRepositoryImpl();

  final AiRemoteConfigDatasource _remoteConfigDatasource;
  final AiGateway? _gatewayOverride;
  final AiGatewayFactory _gatewayFactory;
  final AiCacheDatasource _cacheDatasource;
  final AiPolicyService _policyService;
  final AiPromptRegistry _promptRegistry;
  final AiRequestGuard _requestGuard;
  final AiUsageMonitor _usageMonitor;
  final AiCostGuardMonitor _costGuardMonitor;

  // ── Free / quota-limited ────────────────────────────────────────────────

  @override
  Future<AiResult> summarizeText({required String text, String? title}) {
    return _run(
      AiRequest(action: AiAction.summarizeText, input: text, title: title),
      structured: true,
    );
  }

  @override
  Future<AiResult> simplifyText({required String text}) {
    return _run(AiRequest(action: AiAction.simplifyText, input: text));
  }

  @override
  Future<AiResult> suggestTitle({required String text}) {
    return _run(AiRequest(action: AiAction.suggestTitle, input: text));
  }

  @override
  Future<AiResult> generateNoteFromSource({
    required String sourceText,
    String? sourceLabel,
    String? outputLanguage,
  }) {
    return _run(
      AiRequest(
        action: AiAction.generateNoteFromSource,
        input: sourceText,
        responseLanguage: outputLanguage,
        metadata:
            sourceLabel != null ? {'source_label': sourceLabel} : const {},
      ),
      structured: true,
    );
  }

  // ── Premium — note actions ───────────────────────────────────────────────

  @override
  Future<AiResult> explainText({required String text, String? title}) {
    return _run(
      AiRequest(action: AiAction.explainText, input: text, title: title),
    );
  }

  @override
  Future<AiResult> generateQuiz({
    required String text,
    String? title,
    NoteContext? context,
    String? responseLanguage,
  }) {
    final input = context != null ? context.toPromptContext() : text;
    return _run(
      AiRequest(
        action: AiAction.generateQuiz,
        input: input,
        title: title ?? context?.title,
        noteContext: context,
        responseLanguage: responseLanguage,
        metadata: const <String, String>{
          'quiz_profile': QuizPrompts.cacheProfile,
        },
      ),
      structured: true,
    );
  }

  @override
  Future<AiResult> generateFlashcards({
    required String text,
    String? title,
    NoteContext? context,
    String? responseLanguage,
  }) {
    final input = context != null ? context.toPromptContext() : text;
    return _run(
      AiRequest(
        action: AiAction.generateFlashcards,
        input: input,
        title: title ?? context?.title,
        noteContext: context,
        responseLanguage: responseLanguage,
      ),
      structured: true,
    );
  }

  @override
  Future<AiResult> askAboutNote({
    required String note,
    required String question,
    List<String> history = const <String>[],
    NoteContext? context,
  }) async {
    final normalizedQuestion = question.trim();
    if (normalizedQuestion.isEmpty) {
      throw const AiInputTooLargeFailure('Ask a question first.');
    }
    final input = context != null ? context.toPromptContext() : note;
    return _run(
      AiRequest(
        action: AiAction.askAboutNote,
        input: input,
        question: normalizedQuestion,
        history: history,
        noteContext: context,
      ),
    );
  }

  // ── Premium — Feynman coach ──────────────────────────────────────────────

  @override
  Future<AiResult> generateFeynmanExplanationFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) {
    return _run(
      AiRequest(
        action: AiAction.generateFeynmanExplanation,
        input: context.toPromptContext(),
        noteContext: context,
        responseLanguage: responseLanguage,
      ),
      structured: true,
    );
  }

  @override
  Future<AiResult> evaluateExplanation({
    required NoteContext context,
    required String userExplanation,
    String? responseLanguage,
  }) {
    final trimmed = userExplanation.trim();
    if (trimmed.isEmpty) {
      throw const AiInputTooLargeFailure('Explanation cannot be empty.');
    }
    return _run(
      AiRequest(
        action: AiAction.evaluateExplanation,
        input: trimmed,
        noteContext: context,
        responseLanguage: responseLanguage,
      ),
      structured: true,
    );
  }

  @override
  Future<AiResult> coachFollowUp({
    required NoteContext context,
    required String userMessage,
    List<String> history = const <String>[],
    String? responseLanguage,
  }) {
    final trimmed = userMessage.trim();
    if (trimmed.isEmpty) {
      throw const AiInputTooLargeFailure('Message cannot be empty.');
    }
    return _run(
      AiRequest(
        action: AiAction.coachFollowUp,
        input: trimmed,
        noteContext: context,
        history: history,
        responseLanguage: responseLanguage,
      ),
    );
  }

  @override
  Future<AiResult> generateReviewPlan({
    required NoteContext context,
    required String gapSummary,
    String? responseLanguage,
  }) {
    return _run(
      AiRequest(
        action: AiAction.generateReviewPlan,
        input: gapSummary.trim().isEmpty
            ? 'No specific gaps identified.'
            : gapSummary.trim(),
        noteContext: context,
        responseLanguage: responseLanguage,
      ),
    );
  }

  // ── Core execution pipeline ─────────────────────────────────────────────

  Future<AiResult> _run(
    AiRequest request, {
    bool structured = false,
  }) async {
    final config = await _remoteConfigDatasource.load();
    final action = request.action;
    final started = DateTime.now();

    final policy =
        await _policyService.evaluate(action: action, config: config);
    if (!policy.allowed) {
      final failure = policy.failure ?? const AiDisabledFailure();
      _usageMonitor.requestBlocked(action: action, failure: failure);
      throw failure;
    }

    final input = _requestGuard.validateInput(
      request.input,
      config,
      allowTruncate: true,
    );
    final sanitized = AiRequest(
      action: request.action,
      input: input,
      noteContext: request.noteContext,
      responseLanguage: request.responseLanguage,
      title: request.title?.trim(),
      question: request.question?.trim(),
      history: request.history,
      metadata: request.metadata,
    );

    final cacheKey = _cacheDatasource.fingerprint(
      action: action,
      promptVersion: config.promptVersion,
      modelName: config.modelName,
      input: sanitized.input,
      title: sanitized.title,
      question: sanitized.question,
      responseLanguage: sanitized.responseLanguage,
      metadata: sanitized.metadata,
    );
    final cached = _cacheDatasource.read(cacheKey, config);
    if (cached != null) {
      _usageMonitor.requestCompleted(
        action: action,
        duration: DateTime.now().difference(started),
        totalTokens: cached.totalTokenCount,
        fromCache: true,
      );
      return cached;
    }

    _usageMonitor.requestStarted(action);
    _costGuardMonitor.plannedRequest(
      action: action,
      config: config,
      inputChars: sanitized.input.length,
    );

    try {
      final template = _promptRegistry.templateFor(
        request: sanitized,
        promptVersion: config.promptVersion,
      );
      final backend =
          policy.shouldUseProtectedPath ? 'protected' : config.backend;
      final gateway =
          _gatewayOverride ?? _gatewayFactory.create(backend: backend);
      if (action == AiAction.generateQuiz && structured) {
        final result = await _runQuizWithQualityGuard(
          request: sanitized,
          config: config,
          backend: backend,
          gateway: gateway,
          template: template,
        );
        _cacheDatasource.write(cacheKey, result);
        await _policyService.recordAllowedRequest(action);
        _usageMonitor.requestCompleted(
          action: action,
          duration: DateTime.now().difference(started),
          totalTokens: result.totalTokenCount,
        );
        return result;
      }
      final gatewayRequest = _buildGatewayRequest(
        action: action,
        config: config,
        backend: backend,
        template: template,
      );
      final response = structured
          ? await _callGatewayWithRetry(
              () => gateway.generateStructured(gatewayRequest),
            )
          : await _callGatewayWithRetry(
              () => gateway.generateText(gatewayRequest),
            );
      final result = _resultFor(action, response);
      _cacheDatasource.write(cacheKey, result);
      await _policyService.recordAllowedRequest(action);
      _usageMonitor.requestCompleted(
        action: action,
        duration: DateTime.now().difference(started),
        totalTokens: response.totalTokenCount,
      );
      return result;
    } on AiFailure catch (error) {
      _usageMonitor.requestFailed(
        action: action,
        duration: DateTime.now().difference(started),
        error: error,
      );
      rethrow;
    } on FormatException catch (error) {
      final failure = AiParsingFailure(error.message);
      _usageMonitor.requestFailed(
        action: action,
        duration: DateTime.now().difference(started),
        error: failure,
      );
      throw failure;
    } catch (error) {
      final failure = AiUnknownFailure(error.toString());
      _usageMonitor.requestFailed(
        action: action,
        duration: DateTime.now().difference(started),
        error: failure,
      );
      throw failure;
    }
  }

  Future<AiResult> _runQuizWithQualityGuard({
    required AiRequest request,
    required AiConfig config,
    required String backend,
    required AiGateway gateway,
    required AiPromptTemplate template,
  }) async {
    final initialRequest = _buildGatewayRequest(
      action: AiAction.generateQuiz,
      config: config,
      backend: backend,
      template: template,
    );
    final initialResponse = await _callGatewayWithRetry(
      () => gateway.generateStructured(initialRequest),
    );
    try {
      return _quizResultFromResponse(initialResponse, stage: 'initial');
    } on AiParsingFailure catch (error) {
      _debugQuizLog('retry trigger: ${error.message}');
      final retryRequest = AiRequest(
        action: request.action,
        input: request.input,
        noteContext: request.noteContext,
        responseLanguage: request.responseLanguage,
        title: request.title,
        question: request.question,
        history: request.history,
        metadata: <String, String>{
          ...request.metadata,
          QuizPrompts.retryMetadataKey: error.message,
        },
      );
      final retryTemplate = _promptRegistry.templateFor(
        request: retryRequest,
        promptVersion: config.promptVersion,
      );
      final retriedGatewayRequest = _buildGatewayRequest(
        action: AiAction.generateQuiz,
        config: config,
        backend: backend,
        template: retryTemplate,
      );
      final retriedResponse = await _callGatewayWithRetry(
        () => gateway.generateStructured(retriedGatewayRequest),
      );
      return _quizResultFromResponse(retriedResponse, stage: 'retry');
    }
  }

  Future<AiGatewayResponse> _callGatewayWithRetry(
    Future<AiGatewayResponse> Function() call,
  ) async {
    try {
      return await call();
    } on AiNetworkFailure {
      return call();
    }
  }

  AiGatewayRequest _buildGatewayRequest({
    required AiAction action,
    required AiConfig config,
    required String backend,
    required AiPromptTemplate template,
  }) {
    return AiGatewayRequest(
      model: config.modelName,
      backend: backend,
      location: config.location,
      systemInstruction: template.systemInstruction,
      prompt: template.prompt,
      temperature: config.temperature,
      maxOutputTokens: _tokensFor(action, config.maxOutputTokens),
      timeout: config.timeout,
      responseMimeType:
          template.responseJsonSchema == null ? null : 'application/json',
      responseJsonSchema: template.responseJsonSchema,
    );
  }

  AiResult _resultFor(AiAction action, AiGatewayResponse response) {
    final text = _normalizeText(response.text);
    if (text.isEmpty) {
      throw const AiProviderFailure('Firebase AI returned an empty response.');
    }

    switch (action) {
      case AiAction.summarizeText:
        final summary = SummaryPayloadModel.fromJson(_decodeMap(text));
        if (summary.summary.isEmpty) {
          throw const AiParsingFailure('AI summary was empty.');
        }
        return AiResult(
          action: action,
          text: summary.summary,
          title: summary.title,
          summary: summary.summary,
          promptTokenCount: response.promptTokenCount,
          outputTokenCount: response.candidatesTokenCount,
          totalTokenCount: response.totalTokenCount,
        );

      case AiAction.generateQuiz:
        return _quizResultFromResponse(response, stage: 'standard');

      case AiAction.generateFlashcards:
        final cards = FlashcardPayloadModel.fromJson(_decodeMap(text));
        if (cards.flashcards.isEmpty) {
          throw const AiParsingFailure('AI flashcards were empty.');
        }
        return AiResult(
          action: action,
          text: 'Generated ${cards.flashcards.length} flashcards.',
          title: cards.title,
          flashcards: cards.flashcards,
          promptTokenCount: response.promptTokenCount,
          outputTokenCount: response.candidatesTokenCount,
          totalTokenCount: response.totalTokenCount,
        );

      case AiAction.suggestTitle:
        return AiResult(
          action: action,
          text: _cleanTitle(text),
          title: _cleanTitle(text),
          promptTokenCount: response.promptTokenCount,
          outputTokenCount: response.candidatesTokenCount,
          totalTokenCount: response.totalTokenCount,
        );

      case AiAction.simplifyText:
        return AiResult(
          action: action,
          text: text,
          simplifiedText: text,
          promptTokenCount: response.promptTokenCount,
          outputTokenCount: response.candidatesTokenCount,
          totalTokenCount: response.totalTokenCount,
        );

      case AiAction.evaluateExplanation:
        final payload =
            FeynmanEvaluationPayloadModel.fromJson(_decodeMap(text));
        if (payload.evaluation.coachMessage.isEmpty) {
          throw const AiParsingFailure(
              'AI evaluation coach message was empty.');
        }
        return AiResult(
          action: action,
          text: text,
          evaluation: payload.evaluation,
          promptTokenCount: response.promptTokenCount,
          outputTokenCount: response.candidatesTokenCount,
          totalTokenCount: response.totalTokenCount,
        );

      case AiAction.generateFeynmanExplanation:
        final payload = FeynmanOutputPayloadModel.fromJson(_decodeMap(text));
        if (payload.output.simpleExplanation.isEmpty) {
          throw const AiParsingFailure(
            'AI Feynman explanation was empty.',
          );
        }
        return AiResult(
          action: action,
          text: payload.output.simpleExplanation,
          feynmanOutput: payload.output,
          promptTokenCount: response.promptTokenCount,
          outputTokenCount: response.candidatesTokenCount,
          totalTokenCount: response.totalTokenCount,
        );

      case AiAction.generateNoteFromSource:
        final note = GeneratedNotePayloadModel.fromJson(_decodeMap(text));
        if (note.title.isEmpty) {
          throw const AiParsingFailure('Generated note has no title.');
        }
        return AiResult(
          action: action,
          text: note.noteBody,
          title: note.title,
          summary: note.summary,
          keyPoints: note.keyPoints,
          promptTokenCount: response.promptTokenCount,
          outputTokenCount: response.candidatesTokenCount,
          totalTokenCount: response.totalTokenCount,
        );

      case AiAction.explainText:
      case AiAction.askAboutNote:
      case AiAction.coachFollowUp:
      case AiAction.generateReviewPlan:
        return AiResult(
          action: action,
          text: text,
          promptTokenCount: response.promptTokenCount,
          outputTokenCount: response.candidatesTokenCount,
          totalTokenCount: response.totalTokenCount,
        );
    }
  }

  Map<String, dynamic> _decodeMap(String text) {
    final decoded = jsonDecode(text);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return decoded.cast<String, dynamic>();
    throw const FormatException('AI response was not a JSON object.');
  }

  String _normalizeText(String? text) {
    final value = text?.trim() ?? '';
    if (!value.startsWith('```')) return value;
    final lines = value.split('\n').toList();
    if (lines.isNotEmpty && lines.first.startsWith('```')) lines.removeAt(0);
    if (lines.isNotEmpty && lines.last.trim() == '```') lines.removeLast();
    return lines.join('\n').trim();
  }

  String _cleanTitle(String text) {
    final firstLine = text
        .split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => text.trim());
    return firstLine.replaceAll(RegExp(r'''^["'`]+|["'`]+$'''), '').trim();
  }

  AiResult _quizResultFromResponse(
    AiGatewayResponse response, {
    required String stage,
  }) {
    final text = _normalizeText(response.text);
    if (text.isEmpty) {
      throw const AiProviderFailure('Firebase AI returned an empty response.');
    }
    _debugQuizLog('$stage raw_json=$text');
    final quiz = QuizPayloadModel.fromJson(_decodeMap(text));
    _debugQuizParsed(stage, quiz.questions);
    final issues = _quizValidationIssues(quiz.questions);
    if (issues.isNotEmpty) {
      throw AiParsingFailure(
        'AI quiz failed diversity validation: ${issues.join('; ')}',
      );
    }
    return AiResult(
      action: AiAction.generateQuiz,
      text: 'Generated ${quiz.questions.length} quiz questions.',
      title: quiz.title,
      quizQuestions: quiz.questions,
      promptTokenCount: response.promptTokenCount,
      outputTokenCount: response.candidatesTokenCount,
      totalTokenCount: response.totalTokenCount,
    );
  }

  List<String> _quizValidationIssues(List<AiQuizQuestion> questions) {
    final issues = <String>[];
    if (questions.length < 5 || questions.length > 8) {
      issues.add('question count must be between 5 and 8');
    }
    final normalizedPrompts = <String>{};
    final openingFingerprints = <String>{};
    final questionTypes = <String>{};
    final reasoningTypes = <String>{};
    for (final question in questions) {
      final normalizedPrompt =
          question.prompt.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      if (normalizedPrompt.isEmpty) {
        issues.add('empty prompt');
        continue;
      }
      if (!normalizedPrompts.add(normalizedPrompt)) {
        issues.add('duplicate prompt text');
      }
      final opening = _quizOpeningFingerprint(normalizedPrompt);
      if (!openingFingerprints.add(opening)) {
        issues.add('repeated question opening: $opening');
      }
      if (QuizPrompts.bannedOpenings.any(
        (pattern) => normalizedPrompt.contains(pattern),
      )) {
        issues.add('banned phrasing pattern detected');
      }
      final normalizedType = question.type.trim().toLowerCase();
      if (normalizedType.isEmpty) {
        issues.add('missing question type');
      } else if (!questionTypes.add(normalizedType)) {
        issues.add('repeated question type: $normalizedType');
      }
      if (_isReasoningQuizType(normalizedType)) {
        reasoningTypes.add(normalizedType);
      }
      if (question.options.length != 4) {
        issues.add('question must have exactly 4 options');
      }
      final optionFingerprints = question.options
          .map(
            (option) =>
                option.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim(),
          )
          .toSet();
      if (optionFingerprints.length != question.options.length) {
        issues.add('duplicate options in one question');
      }
    }
    final missingRequiredTypes = QuizPrompts.requiredQuestionTypes
        .where((type) => !questionTypes.contains(type))
        .toList(growable: false);
    if (missingRequiredTypes.isNotEmpty) {
      issues.add(
        'missing required question types: ${missingRequiredTypes.join(', ')}',
      );
    }
    if (reasoningTypes.length < 2) {
      issues.add('not enough reasoning-oriented question types');
    }
    return issues.toSet().toList(growable: false);
  }

  String _quizOpeningFingerprint(String prompt) {
    final words = prompt
        .split(RegExp(r'[^a-z0-9]+'))
        .where((word) => word.isNotEmpty)
        .take(4)
        .toList(growable: false);
    return words.join(' ');
  }

  bool _isReasoningQuizType(String type) {
    return switch (type) {
      'cause_effect' || 'scenario' || 'application' || 'comparison' => true,
      _ => false,
    };
  }

  void _debugQuizParsed(String stage, List<AiQuizQuestion> questions) {
    if (!kDebugMode) return;
    final summary = questions.asMap().entries.map((entry) {
      final question = entry.value;
      final type = question.type.trim().isEmpty ? 'unknown' : question.type;
      return '[${entry.key}] {$type} ${question.prompt}';
    }).join(' || ');
    debugPrint('[ai.quiz] $stage parsed_questions=$summary');
  }

  void _debugQuizLog(String message) {
    if (!kDebugMode) return;
    debugPrint('[ai.quiz] $message');
  }

  int _tokensFor(AiAction action, int defaultTokens) {
    switch (action) {
      case AiAction.suggestTitle:
        return 64;
      case AiAction.simplifyText:
      case AiAction.summarizeText:
      case AiAction.explainText:
      case AiAction.askAboutNote:
      case AiAction.coachFollowUp:
        return defaultTokens;
      case AiAction.generateQuiz:
      case AiAction.generateFlashcards:
        return defaultTokens.clamp(512, 900).toInt();
      case AiAction.generateFeynmanExplanation:
        return defaultTokens.clamp(600, 900).toInt();
      case AiAction.evaluateExplanation:
      case AiAction.generateReviewPlan:
        return 512;
      case AiAction.generateNoteFromSource:
        return defaultTokens.clamp(600, 1200).toInt();
    }
  }
}
