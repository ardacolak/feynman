import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/monitoring/ai_cost_guard_monitor.dart';
import 'package:ogrenme_ui_clone/app/monitoring/ai_usage_monitor.dart';
import 'package:ogrenme_ui_clone/app/text/study_content_heuristics.dart';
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
import 'package:ogrenme_ui_clone/features/ai/data/prompts/flashcard_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/feynman_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/generation_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/quiz_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/services/ai_policy_service.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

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
    String? sourceKind,
    String? outputLanguage,
  }) {
    return _run(
      AiRequest(
        action: AiAction.generateNoteFromSource,
        input: sourceText,
        responseLanguage: outputLanguage,
        metadata: {
          if (sourceLabel != null) 'source_label': sourceLabel,
          if (sourceKind != null) 'source_kind': sourceKind,
        },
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
    final resolvedTitle = title?.trim().isNotEmpty == true
        ? title!.trim()
        : context?.effectiveTitle;
    return _run(
      AiRequest(
        action: AiAction.generateQuiz,
        input: input,
        title: resolvedTitle,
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
    final resolvedTitle = title?.trim().isNotEmpty == true
        ? title!.trim()
        : context?.effectiveTitle;
    return _run(
      AiRequest(
        action: AiAction.generateFlashcards,
        input: input,
        title: resolvedTitle,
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
      if (structured && _supportsStructuredQualityGuard(action)) {
        final result = await _runStructuredWithQualityGuard(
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

  bool _supportsStructuredQualityGuard(AiAction action) {
    return switch (action) {
      AiAction.generateNoteFromSource ||
      AiAction.generateFlashcards ||
      AiAction.generateFeynmanExplanation =>
        true,
      _ => false,
    };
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
      final result = _quizResultFromResponse(
        initialResponse,
        stage: 'initial',
        context: request.noteContext,
      );
      _debugStructuredResult(result, origin: 'initial');
      return result;
    } on AiParsingFailure catch (error) {
      _debugQualityRejection(AiAction.generateQuiz, error.message);
      final retryRequest = _buildQualityRetryRequest(
        request,
        error.message,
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
      try {
        final result = _quizResultFromResponse(
          retriedResponse,
          stage: 'retry',
          context: request.noteContext,
        );
        _debugStructuredResult(result, origin: 'retry');
        return result;
      } on AiParsingFailure catch (retryError) {
        _debugQualityRejection(AiAction.generateQuiz, retryError.message);
        final fallback = _buildQuizFallbackResult(request);
        _debugStructuredResult(fallback, origin: 'fallback');
        return fallback;
      }
    }
  }

  Future<AiResult> _runStructuredWithQualityGuard({
    required AiRequest request,
    required AiConfig config,
    required String backend,
    required AiGateway gateway,
    required AiPromptTemplate template,
  }) async {
    final initialRequest = _buildGatewayRequest(
      action: request.action,
      config: config,
      backend: backend,
      template: template,
    );
    final initialResponse = await _callGatewayWithRetry(
      () => gateway.generateStructured(initialRequest),
    );
    try {
      final result = _validatedStructuredResult(
        request: request,
        response: initialResponse,
        stage: 'initial',
      );
      _debugStructuredResult(result, origin: 'initial');
      return result;
    } on AiParsingFailure catch (error) {
      _debugQualityRejection(request.action, error.message);
      final retryRequest = _buildQualityRetryRequest(request, error.message);
      final retryTemplate = _promptRegistry.templateFor(
        request: retryRequest,
        promptVersion: config.promptVersion,
      );
      final retriedGatewayRequest = _buildGatewayRequest(
        action: request.action,
        config: config,
        backend: backend,
        template: retryTemplate,
      );
      final retriedResponse = await _callGatewayWithRetry(
        () => gateway.generateStructured(retriedGatewayRequest),
      );
      try {
        final result = _validatedStructuredResult(
          request: request,
          response: retriedResponse,
          stage: 'retry',
        );
        _debugStructuredResult(result, origin: 'retry');
        return result;
      } on AiParsingFailure catch (retryError) {
        _debugQualityRejection(request.action, retryError.message);
        final fallback = _buildStructuredFallbackResult(request);
        _debugStructuredResult(fallback, origin: 'fallback');
        return fallback;
      }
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

  AiRequest _buildQualityRetryRequest(AiRequest request, String reason) {
    final metadata = <String, String>{...request.metadata};
    switch (request.action) {
      case AiAction.generateQuiz:
        metadata[QuizPrompts.retryMetadataKey] = reason;
        metadata[QuizPrompts.qualityFeedbackKey] = reason;
        break;
      case AiAction.generateFlashcards:
        metadata[FlashcardPrompts.qualityFeedbackKey] = reason;
        break;
      case AiAction.generateFeynmanExplanation:
        metadata[FeynmanPrompts.qualityFeedbackKey] = reason;
        break;
      case AiAction.generateNoteFromSource:
        metadata[GenerationPrompts.qualityFeedbackKey] = reason;
        break;
      case AiAction.summarizeText:
      case AiAction.simplifyText:
      case AiAction.suggestTitle:
      case AiAction.explainText:
      case AiAction.askAboutNote:
      case AiAction.evaluateExplanation:
      case AiAction.coachFollowUp:
      case AiAction.generateReviewPlan:
        break;
    }
    return AiRequest(
      action: request.action,
      input: request.input,
      noteContext: request.noteContext,
      responseLanguage: request.responseLanguage,
      title: request.title,
      question: request.question,
      history: request.history,
      metadata: metadata,
    );
  }

  AiResult _validatedStructuredResult({
    required AiRequest request,
    required AiGatewayResponse response,
    required String stage,
  }) {
    final parsed = switch (request.action) {
      AiAction.generateNoteFromSource => _noteResultFromResponse(response),
      AiAction.generateFlashcards => _flashcardResultFromResponse(response),
      AiAction.generateFeynmanExplanation => _feynmanResultFromResponse(
          response,
        ),
      _ => _resultFor(request.action, response),
    };
    final issues = _qualityValidationIssuesFor(
      request: request,
      result: parsed,
    );
    if (issues.isNotEmpty) {
      throw AiParsingFailure(
        '${request.action.label} failed quality validation at $stage: ${issues.join('; ')}',
      );
    }
    return parsed;
  }

  List<String> _qualityValidationIssuesFor({
    required AiRequest request,
    required AiResult result,
  }) {
    return switch (request.action) {
      AiAction.generateNoteFromSource => _noteValidationIssues(
          request: request,
          result: result,
        ),
      AiAction.generateFlashcards => _flashcardValidationIssues(
          result.flashcards,
          context: _noteContextForRequest(request),
        ),
      AiAction.generateFeynmanExplanation => _feynmanValidationIssues(
          result.feynmanOutput,
          context: _noteContextForRequest(request),
        ),
      _ => const <String>[],
    };
  }

  AiResult _flashcardResultFromResponse(AiGatewayResponse response) {
    final text = _normalizeText(response.text);
    if (text.isEmpty) {
      throw const AiProviderFailure('Firebase AI returned an empty response.');
    }
    final cards = FlashcardPayloadModel.fromJson(_decodeMap(text));
    if (cards.flashcards.isEmpty) {
      throw const AiParsingFailure('AI flashcards were empty.');
    }
    return AiResult(
      action: AiAction.generateFlashcards,
      text: 'Generated ${cards.flashcards.length} flashcards.',
      title: cards.title,
      flashcards: cards.flashcards,
      promptTokenCount: response.promptTokenCount,
      outputTokenCount: response.candidatesTokenCount,
      totalTokenCount: response.totalTokenCount,
    );
  }

  AiResult _feynmanResultFromResponse(AiGatewayResponse response) {
    final text = _normalizeText(response.text);
    if (text.isEmpty) {
      throw const AiProviderFailure('Firebase AI returned an empty response.');
    }
    final payload = FeynmanOutputPayloadModel.fromJson(_decodeMap(text));
    if (payload.output.simpleExplanation.isEmpty) {
      throw const AiParsingFailure('AI Feynman explanation was empty.');
    }
    return AiResult(
      action: AiAction.generateFeynmanExplanation,
      text: payload.output.simpleExplanation,
      feynmanOutput: payload.output,
      promptTokenCount: response.promptTokenCount,
      outputTokenCount: response.candidatesTokenCount,
      totalTokenCount: response.totalTokenCount,
    );
  }

  AiResult _noteResultFromResponse(AiGatewayResponse response) {
    final text = _normalizeText(response.text);
    if (text.isEmpty) {
      throw const AiProviderFailure('Firebase AI returned an empty response.');
    }
    final note = GeneratedNotePayloadModel.fromJson(_decodeMap(text));
    if (note.title.isEmpty) {
      throw const AiParsingFailure('Generated note has no title.');
    }
    return AiResult(
      action: AiAction.generateNoteFromSource,
      text: note.noteBody,
      title: note.title,
      summary: note.summary,
      keyPoints: note.keyPoints,
      promptTokenCount: response.promptTokenCount,
      outputTokenCount: response.candidatesTokenCount,
      totalTokenCount: response.totalTokenCount,
    );
  }

  AiResult _buildStructuredFallbackResult(AiRequest request) {
    return switch (request.action) {
      AiAction.generateNoteFromSource => _buildNoteFallbackResult(request),
      AiAction.generateFlashcards => _buildFlashcardFallbackResult(request),
      AiAction.generateFeynmanExplanation => _buildFeynmanFallbackResult(
          request,
        ),
      _ => throw AiParsingFailure(
          'No structured fallback exists for ${request.action.cacheKey}.',
        ),
    };
  }

  AiResult _buildNoteFallbackResult(AiRequest request) {
    final profile = StudyContentHeuristics.buildContentProfile(
      title: request.title,
      noteBody: request.input,
      transcript: request.input,
      sourceKind: request.metadata['source_kind'],
    );
    final title = profile.topic.trim().isEmpty
        ? StudyContentHeuristics.resolveTopicTitle(
            preferredTitle: request.title,
            noteBody: request.input,
            transcript: request.input,
            fallback: 'Generated note',
          )
        : profile.topic;
    final keyPoints = _dedupedSemanticLines(<String>[
      if (profile.problem.isNotEmpty) profile.problem,
      if (profile.goal.isNotEmpty) profile.goal,
      if (profile.proposedApproach.isNotEmpty) profile.proposedApproach,
      if (profile.performanceEvaluation.isNotEmpty)
        profile.performanceEvaluation,
      if (profile.conclusion.isNotEmpty) profile.conclusion,
      ...profile.highlights,
    ], maxItems: 5);
    final summary =
        keyPoints.isNotEmpty ? keyPoints.first : 'This note focuses on $title.';
    final noteBody = <String>[
      title,
      '',
      'Summary',
      summary,
      if (profile.problem.isNotEmpty) ...[
        '',
        'Problem',
        profile.problem,
      ],
      if (profile.goal.isNotEmpty) ...[
        '',
        'Goal',
        profile.goal,
      ],
      if (profile.proposedApproach.isNotEmpty) ...[
        '',
        'Approach',
        profile.proposedApproach,
      ],
      if (profile.architectureComponents.isNotEmpty) ...[
        '',
        'Architecture or components',
        profile.architectureComponents.join(', '),
      ],
      if (profile.technologiesTools.isNotEmpty) ...[
        '',
        'Technologies or tools',
        profile.technologiesTools.join(', '),
      ],
      if (profile.performanceEvaluation.isNotEmpty) ...[
        '',
        'Results or evaluation',
        profile.performanceEvaluation,
      ],
      if (profile.conclusion.isNotEmpty) ...[
        '',
        'Conclusion',
        profile.conclusion,
      ],
      if (keyPoints.isNotEmpty) ...[
        '',
        'Key takeaways',
        ...keyPoints.map((point) => '- $point'),
      ],
    ].join('\n');
    return AiResult(
      action: AiAction.generateNoteFromSource,
      text: noteBody.trim(),
      title: title,
      summary: summary,
      keyPoints: keyPoints,
    );
  }

  AiResult _buildFlashcardFallbackResult(AiRequest request) {
    final context = _noteContextForRequest(request);
    final cards = _fallbackEvidenceFromContext(context)
        .take(6)
        .map(
          (evidence) => AiFlashcard(
            prompt: evidence.prompt,
            answer: evidence.answer,
            hint: _buildHint(evidence.answer),
            sourceSnippet: evidence.answer,
          ),
        )
        .toList(growable: false);
    return AiResult(
      action: AiAction.generateFlashcards,
      text: 'Generated ${cards.length} flashcards.',
      title: context.effectiveTitle,
      flashcards: cards,
    );
  }

  AiResult _buildQuizFallbackResult(AiRequest request) {
    final context = _noteContextForRequest(request);
    final profile = context.contentProfile;
    final title = context.effectiveTitle;
    final problem = profile.problem.isNotEmpty
        ? profile.problem
        : (context.summary.trim().isNotEmpty
            ? context.summary.trim()
            : context.conceptSummary);
    final approach = profile.proposedApproach.isNotEmpty
        ? profile.proposedApproach
        : (context.keyPoints.isNotEmpty
            ? context.keyPoints.first
            : context.noteBody);
    final architecture = profile.architectureComponents.isNotEmpty
        ? profile.architectureComponents.join(', ')
        : (profile.technologiesTools.isNotEmpty
            ? profile.technologiesTools.join(', ')
            : approach);
    final evaluation = profile.performanceEvaluation.isNotEmpty
        ? profile.performanceEvaluation
        : (profile.conclusion.isNotEmpty
            ? profile.conclusion
            : (context.summary.trim().isNotEmpty
                ? context.summary.trim()
                : context.noteBody));
    final scenarioAnswer =
        approach.trim().isEmpty ? context.noteBody : approach;

    final questions = <AiQuizQuestion>[
      AiQuizQuestion(
        type: 'definition',
        prompt: 'What problem or topic is central to $title?',
        options: _optionsForFallbackAnswer(
          correct: problem,
          distractors: const <String>[
            'A visual formatting choice unrelated to the source.',
            'A scheduling reminder without conceptual evidence.',
            'A conclusion the source does not make.',
          ],
          correctIndex: 0,
        ),
        correctIndex: 0,
        explanation: 'The note frames this as the main focus.',
        sourceSnippet: problem,
      ),
      AiQuizQuestion(
        type: 'cause_effect',
        prompt: 'What does the proposed approach in $title lead to?',
        options: _optionsForFallbackAnswer(
          correct: approach,
          distractors: const <String>[
            'It removes the need to understand the topic.',
            'It changes the subject to an unrelated example.',
            'It ignores the main source evidence.',
          ],
          correctIndex: 1,
        ),
        correctIndex: 1,
        explanation:
            'This answer reflects the mechanism described in the note.',
        sourceSnippet: approach,
      ),
      AiQuizQuestion(
        type: 'application',
        prompt: 'How would a learner apply the architecture or components?',
        options: _optionsForFallbackAnswer(
          correct: architecture,
          distractors: const <String>[
            'Treat the file name as the main evidence.',
            'Ignore the system pieces described by the source.',
            'Replace the source topic with an unrelated example.',
          ],
          correctIndex: 0,
        ),
        correctIndex: 0,
        explanation:
            'The application answer uses the components named by the note.',
        sourceSnippet: architecture,
      ),
      AiQuizQuestion(
        type: 'comparison',
        prompt: 'Which supported detail best distinguishes the result?',
        options: _optionsForFallbackAnswer(
          correct: evaluation.trim().isEmpty ? context.summary : evaluation,
          distractors: const <String>[
            'A design preference not discussed by the source.',
            'A conclusion unrelated to the described approach.',
            'A background claim without source support.',
          ],
          correctIndex: 2,
        ),
        correctIndex: 2,
        explanation:
            'This detail is one of the concrete supported findings or takeaways.',
        sourceSnippet: evaluation.trim().isEmpty ? context.summary : evaluation,
      ),
      AiQuizQuestion(
        type: 'scenario',
        prompt:
            'For a practical use of $title, which choice matches the source idea?',
        options: _optionsForFallbackAnswer(
          correct: scenarioAnswer,
          distractors: const <String>[
            'Use an unrelated rule that the source never describes.',
            'Ignore the approach and guess from background context.',
            'Assume the topic has no usable explanation.',
          ],
          correctIndex: 3,
        ),
        correctIndex: 3,
        explanation:
            'The best scenario answer stays grounded in the note evidence.',
        sourceSnippet: scenarioAnswer,
      ),
    ];
    return AiResult(
      action: AiAction.generateQuiz,
      text: 'Generated ${questions.length} quiz questions.',
      title: title,
      quizQuestions: questions,
    );
  }

  AiResult _buildFeynmanFallbackResult(AiRequest request) {
    final context = _noteContextForRequest(request);
    final profile = context.contentProfile;
    final simpleExplanation = <String>[
      'This note is about ${context.effectiveTitle}.',
      if (profile.problem.isNotEmpty)
        'It focuses on ${_lowercaseFirst(profile.problem)}.',
      if (profile.proposedApproach.isNotEmpty)
        'In simple terms, it works by ${_lowercaseFirst(profile.proposedApproach)}.',
      if (profile.architectureComponents.isNotEmpty)
        'The main pieces are ${profile.architectureComponents.join(', ')}.',
      if (profile.technologiesTools.isNotEmpty)
        'It relies on ${profile.technologiesTools.join(', ')}.',
      if (profile.performanceEvaluation.isNotEmpty)
        'An important result is that ${_lowercaseFirst(profile.performanceEvaluation)}.',
      if (profile.conclusion.isNotEmpty)
        'The main takeaway is that ${_lowercaseFirst(profile.conclusion)}.',
    ].join(' ');
    final keyConcepts = _dedupedSemanticLines(<String>[
      ...profile.architectureComponents,
      ...profile.technologiesTools,
      ...context.keyPoints,
      ...profile.highlights,
    ], maxItems: 5);
    final output = FeynmanOutput(
      simpleExplanation: simpleExplanation.trim(),
      keyConcepts: keyConcepts.take(4).toList(growable: false),
      misunderstandings: const <String>[
        'Do not confuse the topic with filenames, page counts, or upload metadata.',
      ],
      knowledgeGaps: _dedupedSemanticLines(<String>[
        if (profile.problem.isNotEmpty)
          'Explain the main problem in one short sentence.',
        if (profile.proposedApproach.isNotEmpty)
          'Describe how the approach solves the problem with simple words.',
        if (profile.performanceEvaluation.isNotEmpty)
          'State the key result or evaluation finding clearly.',
      ], maxItems: 3),
      checkQuestions: _dedupedSemanticLines(<String>[
        'What problem does this note try to solve?',
        'How does the main approach work in simple words?',
        if (profile.performanceEvaluation.isNotEmpty)
          'What result or evaluation point should you remember?',
      ], maxItems: 3),
      nextStep:
          'Explain the problem, approach, and result again in your own words.',
    );
    return AiResult(
      action: AiAction.generateFeynmanExplanation,
      text: output.simpleExplanation,
      feynmanOutput: output,
    );
  }

  NoteContext _noteContextForRequest(AiRequest request) {
    final existing = request.noteContext;
    if (existing != null) return existing;
    final highlights = StudyContentHeuristics.buildSemanticHighlights(
      request.input,
      maxItems: 4,
    );
    return NoteContext(
      noteId: 'generated_context',
      title: request.title ?? '',
      summary: highlights.isEmpty ? '' : highlights.first,
      keyPoints: highlights,
      noteBody: request.input,
      transcript: request.input.trim().isEmpty ? null : request.input,
    );
  }

  List<String> _noteValidationIssues({
    required AiRequest request,
    required AiResult result,
  }) {
    final issues = <String>[];
    final title = result.title?.trim() ?? '';
    final summary = result.summary?.trim() ?? '';
    final body = result.text.trim();
    if (StudyContentHeuristics.looksLikeGarbageTitle(title)) {
      issues.add('title looks numeric or metadata-driven');
    }
    if (summary.isEmpty ||
        StudyContentHeuristics.looksLikeMetadataLine(summary) ||
        StudyContentHeuristics.isGenericStudyPhrase(summary)) {
      issues.add('summary is empty, generic, or metadata-driven');
    }
    if (body.length < 180) {
      issues.add('note body is too short');
    }
    if (StudyContentHeuristics.looksMetadataDriven(body)) {
      issues.add('note body leans on metadata instead of content');
    }
    final semanticKeyPoints =
        _dedupedSemanticLines(result.keyPoints, maxItems: 8);
    if (semanticKeyPoints.length < 2) {
      issues.add('not enough distinct key points');
    }
    final overlap = _sharedSemanticTokenCount(
      request.input,
      [summary, body, ...semanticKeyPoints].join(' '),
    );
    if (request.metadata['source_kind'] == 'pdf' && overlap < 3) {
      issues.add('note output is weakly grounded in the PDF topic');
    }
    final profile = StudyContentHeuristics.buildContentProfile(
      title: title,
      summary: summary,
      keyPoints: semanticKeyPoints,
      noteBody: body,
      transcript: request.input,
      sourceKind: request.metadata['source_kind'],
    );
    if (request.metadata['source_kind'] == 'pdf' &&
        profile.highlights.length < 2) {
      issues.add('PDF note is missing strong semantic highlights');
    }
    if (request.metadata['source_kind'] == 'pdf' &&
        profile.isAcademicLike &&
        !profile.hasAcademicStructure) {
      issues.add('academic PDF structure was not captured');
    }
    return issues.toSet().toList(growable: false);
  }

  List<String> _flashcardValidationIssues(
    List<AiFlashcard> cards, {
    required NoteContext context,
  }) {
    final issues = <String>[];
    if (cards.length < 4 || cards.length > 6) {
      issues.add('flashcard count must be between 4 and 6');
    }
    final seenFronts = <String>[];
    final seenEvidence = <String>[];
    final coveredAxes = <String>{};
    final coveredSourceChunks = <String>{};
    final sourceCoverage = _SourceCoverageAccumulator();
    final profile = context.contentProfile;
    final availablePages = context.sourceChunks
        .map(_sourcePrimaryPageKey)
        .where((item) => item != '?')
        .toSet()
        .length;
    final availableHeadings = context.sourceChunks
        .map(_sourceHeadingKey)
        .where((item) => item.isNotEmpty)
        .toSet()
        .length;
    for (final card in cards) {
      final front = card.prompt.trim();
      final answer = card.answer.trim();
      final evidence = card.sourceSnippet.trim().isEmpty
          ? answer
          : card.sourceSnippet.trim();
      if (front.isEmpty || answer.isEmpty) {
        issues.add('flashcard front/back cannot be empty');
        continue;
      }
      if (FlashcardPrompts.bannedFrontPatterns.any(
        (pattern) => front.toLowerCase().contains(pattern),
      )) {
        issues.add('generic flashcard prompt detected');
      }
      if (StudyContentHeuristics.looksLikeMetadataLine(answer) ||
          StudyContentHeuristics.looksMetadataDriven(answer)) {
        issues.add('flashcard answer looks metadata-driven');
      }
      if (StudyContentHeuristics.isGenericStudyPhrase(front)) {
        issues.add('flashcard front is too generic');
      }
      if (seenFronts.any(
        (existing) =>
            StudyContentHeuristics.areSemanticallySimilar(existing, front),
      )) {
        issues.add('flashcard prompts repeat the same concept');
      }
      if (seenEvidence.any(
        (existing) =>
            StudyContentHeuristics.areSemanticallySimilar(existing, evidence),
      )) {
        issues.add('flashcard evidence repeats');
      }
      seenFronts.add(front);
      seenEvidence.add(evidence);
      final sourceMatch = _matchSourceChunk(context, evidence);
      if (sourceMatch != null) {
        coveredSourceChunks.add(sourceMatch.chunk.id);
        sourceCoverage.record(sourceMatch.chunk);
      }
      coveredAxes.addAll(_coverageAxesForText(evidence, profile));
    }
    if (context.sourceChunks.length >= 3) {
      final requiredSources = math.min(3, context.sourceChunks.length);
      if (coveredSourceChunks.length < requiredSources) {
        issues.add('flashcards do not cover enough distinct source chunks');
      }
    }
    if (availablePages > 1 &&
        sourceCoverage.mappedEvidenceCount >= 3 &&
        sourceCoverage.dominantPageShare > 0.5) {
      issues.add('flashcards are dominated by one page');
    }
    if (availableHeadings > 1 &&
        sourceCoverage.mappedEvidenceCount >= 3 &&
        sourceCoverage.distinctHeadings < 2) {
      issues.add('flashcards are dominated by one heading');
    }
    if (profile.hasAcademicStructure &&
        coveredAxes.where((axis) => axis != 'concept').length < 3) {
      issues.add('flashcards do not cover enough academic concept axes');
    }
    return issues.toSet().toList(growable: false);
  }

  List<String> _feynmanValidationIssues(
    FeynmanOutput? output, {
    required NoteContext context,
  }) {
    final issues = <String>[];
    final explanation = output?.simpleExplanation.trim() ?? '';
    if (explanation.length < 90) {
      issues.add('simple explanation is too short');
    }
    if (StudyContentHeuristics.looksMetadataDriven(explanation) ||
        StudyContentHeuristics.isGenericStudyPhrase(explanation)) {
      issues.add('simple explanation is generic or metadata-driven');
    }
    final keyConcepts = output?.keyConcepts ?? const <String>[];
    if (_dedupedSemanticLines(keyConcepts, maxItems: 8).length < 2) {
      issues.add('not enough distinct key concepts');
    }
    final checkQuestions = output?.checkQuestions ?? const <String>[];
    if (_dedupedSemanticLines(checkQuestions, maxItems: 8).length < 2) {
      issues.add('not enough distinct check questions');
    }
    final overlap = _sharedSemanticTokenCount(
      context.toPromptContext(),
      [
        explanation,
        ...keyConcepts,
        ...(output?.knowledgeGaps ?? const <String>[]),
      ].join(' '),
    );
    if (overlap < 3) {
      issues.add('feynman explanation is weakly grounded in the note');
    }
    return issues.toSet().toList(growable: false);
  }

  List<String> _dedupedSemanticLines(
    Iterable<String> input, {
    required int maxItems,
  }) {
    final output = <String>[];
    for (final item in input) {
      final normalized = item.trim();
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
      if (output.length == maxItems) break;
    }
    return output;
  }

  int _sharedSemanticTokenCount(String first, String second) {
    final firstTokens = StudyContentHeuristics.semanticFingerprint(
      first,
      maxTerms: 12,
    ).split(' ').where((item) => item.isNotEmpty).toSet();
    final secondTokens = StudyContentHeuristics.semanticFingerprint(
      second,
      maxTerms: 12,
    ).split(' ').where((item) => item.isNotEmpty).toSet();
    return firstTokens.intersection(secondTokens).length;
  }

  Set<String> _coverageAxesForText(
    String text,
    StudyContentProfile profile,
  ) {
    final axes = <String>{};
    final normalized = text.trim();
    final lower = normalized.toLowerCase();
    if (profile.problem.isNotEmpty &&
        (StudyContentHeuristics.areSemanticallySimilar(
              normalized,
              profile.problem,
            ) ||
            lower.contains('problem') ||
            lower.contains('challenge'))) {
      axes.add('problem');
    }
    if (profile.goal.isNotEmpty &&
        StudyContentHeuristics.areSemanticallySimilar(
            normalized, profile.goal)) {
      axes.add('goal');
    }
    if (profile.proposedApproach.isNotEmpty &&
        (StudyContentHeuristics.areSemanticallySimilar(
              normalized,
              profile.proposedApproach,
            ) ||
            lower.contains('approach') ||
            lower.contains('method') ||
            lower.contains('framework') ||
            lower.contains('pipeline'))) {
      axes.add('approach');
    }
    if (profile.architectureComponents.any(
      (component) =>
          StudyContentHeuristics.areSemanticallySimilar(normalized, component),
    )) {
      axes.add('architecture');
    }
    if (profile.technologiesTools.any(
      (technology) =>
          normalized.toLowerCase().contains(technology.toLowerCase()),
    )) {
      axes.add('technology');
    }
    if (profile.performanceEvaluation.isNotEmpty &&
        StudyContentHeuristics.areSemanticallySimilar(
          normalized,
          profile.performanceEvaluation,
        )) {
      axes.add('evaluation');
    }
    if (profile.conclusion.isNotEmpty &&
        StudyContentHeuristics.areSemanticallySimilar(
          normalized,
          profile.conclusion,
        )) {
      axes.add('conclusion');
    }
    if (axes.isEmpty) {
      axes.add('concept');
    }
    return axes;
  }

  List<_FallbackEvidence> _fallbackEvidenceFromContext(NoteContext context) {
    final profile = context.contentProfile;
    final seeds = <_FallbackEvidence>[
      ...context.sourceChunks.take(6).map(
            (chunk) => _FallbackEvidence(
              prompt: chunk.concepts.isNotEmpty
                  ? 'How does ${chunk.concepts.first} work in the source?'
                  : 'What does ${chunk.label} explain?',
              answer: chunk.summary.trim().isEmpty
                  ? chunk.text.trim()
                  : '[${chunk.id}] ${chunk.summary.trim()}',
            ),
          ),
      if (profile.problem.isNotEmpty)
        _FallbackEvidence(
          prompt: 'What problem does ${context.effectiveTitle} focus on?',
          answer: profile.problem,
        ),
      if (profile.goal.isNotEmpty)
        _FallbackEvidence(
          prompt: 'What is the main goal of ${context.effectiveTitle}?',
          answer: profile.goal,
        ),
      if (profile.proposedApproach.isNotEmpty)
        _FallbackEvidence(
          prompt: 'How does the note approach ${context.effectiveTitle}?',
          answer: profile.proposedApproach,
        ),
      if (profile.architectureComponents.isNotEmpty)
        _FallbackEvidence(
          prompt: 'Which components or stages make the idea work?',
          answer: profile.architectureComponents.join(', '),
        ),
      if (profile.technologiesTools.isNotEmpty)
        _FallbackEvidence(
          prompt: 'Which technologies or tools are central to the note?',
          answer: profile.technologiesTools.join(', '),
        ),
      if (profile.performanceEvaluation.isNotEmpty)
        _FallbackEvidence(
          prompt: 'What result or evaluation point should you remember?',
          answer: profile.performanceEvaluation,
        ),
      if (profile.conclusion.isNotEmpty)
        _FallbackEvidence(
          prompt: 'What is the main conclusion or takeaway?',
          answer: profile.conclusion,
        ),
      ...context.keyPoints.map(
        (point) => _FallbackEvidence(
          prompt:
              'What role does ${_conceptLabel(point)} play in ${context.effectiveTitle}?',
          answer: point,
        ),
      ),
      ...profile.highlights.map(
        (highlight) => _FallbackEvidence(
          prompt:
              'How does ${_conceptLabel(highlight)} support ${context.effectiveTitle}?',
          answer: highlight,
        ),
      ),
    ];
    final unique = <_FallbackEvidence>[];
    for (final seed in seeds) {
      if (seed.answer.trim().isEmpty ||
          unique.any(
            (existing) => StudyContentHeuristics.areSemanticallySimilar(
              existing.answer,
              seed.answer,
            ),
          )) {
        continue;
      }
      unique.add(seed);
    }
    return unique;
  }

  List<String> _optionsForFallbackAnswer({
    required String correct,
    required List<String> distractors,
    required int correctIndex,
  }) {
    final safeCorrect = correct.trim().isEmpty
        ? 'The note highlights this as an important idea.'
        : correct.trim();
    final cleanedDistractors = distractors
        .where(
          (item) =>
              item.trim().isNotEmpty &&
              !StudyContentHeuristics.areSemanticallySimilar(item, safeCorrect),
        )
        .take(3)
        .toList(growable: true);
    const fallbackDistractors = <String>[
      'A different idea not described by the source.',
      'A background detail without evidence.',
      'A conclusion the source does not make.',
      'An unrelated example from outside the topic.',
    ];
    var fallbackIndex = 0;
    while (cleanedDistractors.length < 3 &&
        fallbackIndex < fallbackDistractors.length * 2) {
      final fallback =
          fallbackDistractors[fallbackIndex % fallbackDistractors.length];
      fallbackIndex++;
      if (cleanedDistractors.any(
            (item) => StudyContentHeuristics.areSemanticallySimilar(
              item,
              fallback,
            ),
          ) ||
          StudyContentHeuristics.areSemanticallySimilar(
            fallback,
            safeCorrect,
          )) {
        continue;
      }
      cleanedDistractors.add(fallback);
    }
    var numberedFallback = 1;
    while (cleanedDistractors.length < 3) {
      cleanedDistractors
          .add('Alternative unsupported choice $numberedFallback');
      numberedFallback++;
    }
    final options = <String>[];
    var distractorIndex = 0;
    for (int index = 0; index < 4; index++) {
      if (index == correctIndex) {
        options.add(safeCorrect);
      } else {
        options.add(cleanedDistractors[distractorIndex]);
        distractorIndex++;
      }
    }
    return options;
  }

  String _buildHint(String text) {
    final words = text
        .split(RegExp(r'\s+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .take(6)
        .toList(growable: false);
    if (words.isEmpty) {
      return 'Explain the idea in simple language.';
    }
    return 'Starts with: ${words.join(' ')}${text.split(RegExp(r'\s+')).length > words.length ? '...' : ''}';
  }

  String _lowercaseFirst(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return trimmed;
    return '${trimmed[0].toLowerCase()}${trimmed.substring(1)}';
  }

  String _conceptLabel(String text) {
    final fingerprint = StudyContentHeuristics.semanticFingerprint(
      text,
      maxTerms: 4,
    );
    final source = fingerprint.isEmpty ? text : fingerprint;
    final words = source
        .split(RegExp(r'\s+'))
        .map((word) => word.trim())
        .where((word) => word.isNotEmpty)
        .take(4)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .toList(growable: false);
    return words.isEmpty ? 'This Concept' : words.join(' ');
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
        return _flashcardResultFromResponse(response);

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
        return _feynmanResultFromResponse(response);

      case AiAction.generateNoteFromSource:
        return _noteResultFromResponse(response);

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
    NoteContext? context,
  }) {
    final text = _normalizeText(response.text);
    if (text.isEmpty) {
      throw const AiProviderFailure('Firebase AI returned an empty response.');
    }
    _debugQuizLog('$stage raw_json=$text');
    final quiz = QuizPayloadModel.fromJson(_decodeMap(text));
    _debugQuizParsed(stage, quiz.questions);
    final issues = _quizValidationIssues(
      quiz.questions,
      context: context,
    );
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

  List<String> _quizValidationIssues(
    List<AiQuizQuestion> questions, {
    NoteContext? context,
  }) {
    final issues = <String>[];
    if (questions.length < 5 || questions.length > 8) {
      issues.add('question count must be between 5 and 8');
    }
    final questionTypes = <String>{};
    final reasoningTypes = <String>{};
    final semanticPrompts = <String>[];
    final evidenceSnippets = <String>[];
    final coveredAxes = <String>{};
    final coveredSourceChunks = <String>{};
    final sourceCoverage = _SourceCoverageAccumulator();
    final profile = context?.contentProfile;
    final availablePages = context == null
        ? 0
        : context.sourceChunks
            .map(_sourcePrimaryPageKey)
            .where((item) => item != '?')
            .toSet()
            .length;
    final availableHeadings = context == null
        ? 0
        : context.sourceChunks
            .map(_sourceHeadingKey)
            .where((item) => item.isNotEmpty)
            .toSet()
            .length;
    for (final question in questions) {
      final normalizedPrompt =
          question.prompt.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      if (normalizedPrompt.isEmpty) {
        issues.add('empty prompt');
        continue;
      }
      if (semanticPrompts.any(
        (existing) => StudyContentHeuristics.areSemanticallySimilar(
          existing,
          normalizedPrompt,
        ),
      )) {
        issues.add('duplicate prompt text');
      }
      semanticPrompts.add(normalizedPrompt);
      final opening = _quizOpeningFingerprint(normalizedPrompt);
      if (semanticPrompts
              .where(
                (existing) => _quizOpeningFingerprint(existing) == opening,
              )
              .length >
          1) {
        issues.add('repeated question opening: $opening');
      }
      if (QuizPrompts.bannedOpenings.any(
        (pattern) => normalizedPrompt.contains(pattern),
      )) {
        issues.add('banned phrasing pattern detected');
      }
      if (StudyContentHeuristics.isGenericStudyPhrase(question.prompt)) {
        issues.add('generic prompt phrasing detected');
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
      final sourceSnippet = question.sourceSnippet.trim();
      if (sourceSnippet.isEmpty) {
        issues.add('missing source snippet');
      } else {
        if (StudyContentHeuristics.looksLikeMetadataLine(sourceSnippet) ||
            StudyContentHeuristics.looksMetadataDriven(sourceSnippet)) {
          issues.add('source snippet looks metadata-driven');
        }
        final strictEvidenceDedupe = (context?.sourceChunks.length ?? 0) >= 2;
        if (evidenceSnippets.any((existing) {
          if (existing.toLowerCase() == sourceSnippet.toLowerCase()) {
            return true;
          }
          return strictEvidenceDedupe &&
              StudyContentHeuristics.areSemanticallySimilar(
                existing,
                sourceSnippet,
              );
        })) {
          issues.add('source evidence repeats across questions');
        }
        evidenceSnippets.add(sourceSnippet);
        final sourceMatch =
            context == null ? null : _matchSourceChunk(context, sourceSnippet);
        if (sourceMatch != null) {
          coveredSourceChunks.add(sourceMatch.chunk.id);
          sourceCoverage.record(sourceMatch.chunk);
        }
        if (profile != null) {
          coveredAxes.addAll(_coverageAxesForText(sourceSnippet, profile));
        }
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
    if (profile != null &&
        profile.hasAcademicStructure &&
        coveredAxes.where((axis) => axis != 'concept').length < 3) {
      issues.add('quiz does not cover enough academic axes');
    }
    if ((context?.sourceChunks.length ?? 0) >= 3) {
      final requiredSources = math.min(3, context!.sourceChunks.length);
      if (coveredSourceChunks.length < requiredSources) {
        issues.add('quiz does not cover enough distinct source chunks');
      }
    }
    if (availablePages > 1 &&
        sourceCoverage.mappedEvidenceCount >= 3 &&
        sourceCoverage.dominantPageShare > 0.5) {
      issues.add('quiz is dominated by one page');
    }
    if (availableHeadings > 1 &&
        sourceCoverage.mappedEvidenceCount >= 3 &&
        sourceCoverage.distinctHeadings < 2) {
      issues.add('quiz is dominated by one heading');
    }
    return issues.toSet().toList(growable: false);
  }

  String? _matchedSourceChunkKey(NoteContext context, String evidence) {
    return _matchSourceChunk(context, evidence)?.chunk.id;
  }

  _SourceChunkMatch? _matchSourceChunk(NoteContext context, String evidence) {
    final normalizedEvidence = evidence.trim();
    if (normalizedEvidence.isEmpty || context.sourceChunks.isEmpty) {
      return null;
    }
    final lowerEvidence = normalizedEvidence.toLowerCase();
    final evidenceTokens = _sourceMatchTokens(normalizedEvidence);
    _SourceChunkMatch? best;
    for (final chunk in context.sourceChunks) {
      var score = 0.0;
      if (lowerEvidence.contains(chunk.id.toLowerCase())) {
        score += 3.0;
      }
      if (chunk.pageLabel.isNotEmpty &&
          lowerEvidence.contains(chunk.pageLabel.toLowerCase())) {
        score += 2.0;
      }
      final headingKey = _sourceHeadingKey(chunk);
      if (headingKey.isNotEmpty && lowerEvidence.contains(headingKey)) {
        score += 1.2;
      }
      final candidates = <String>[
        chunk.summary,
        ...chunk.concepts,
        ...chunk.relations,
        chunk.text,
      ].where((item) => item.trim().isNotEmpty).join(' ');
      final candidateTokens = _sourceMatchTokens(candidates);
      score += _sourceMatchOverlap(evidenceTokens, candidateTokens) * 2.4;
      if (chunk.summary.trim().isNotEmpty &&
          StudyContentHeuristics.areSemanticallySimilar(
            chunk.summary,
            normalizedEvidence,
            threshold: 0.58,
          )) {
        score += 0.9;
      }
      if (StudyContentHeuristics.areSemanticallySimilar(
        chunk.text,
        normalizedEvidence,
        threshold: 0.58,
      )) {
        score += 0.6;
      }
      if (best == null || score > best.score) {
        best = _SourceChunkMatch(chunk: chunk, score: score);
      }
    }
    if (best == null || best.score < 0.9) {
      return null;
    }
    return best;
  }

  Set<String> _sourceMatchTokens(String text) {
    return text
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9#+.-]+'))
        .where((token) => token.length >= 3)
        .where((token) => !_sourceMatchStopWords.contains(token))
        .toSet();
  }

  double _sourceMatchOverlap(Set<String> first, Set<String> second) {
    if (first.isEmpty || second.isEmpty) return 0.0;
    final shared = first.intersection(second).length.toDouble();
    final minSize = math.min(first.length, second.length).toDouble();
    return minSize == 0 ? 0.0 : shared / minSize;
  }

  String _sourcePrimaryPageKey(SourceChunk chunk) {
    final page = chunk.pageStart ?? chunk.pageEnd;
    return page == null ? '?' : page.toString();
  }

  String _sourceHeadingKey(SourceChunk chunk) {
    final label = StudyContentHeuristics.normalizeInlineText(
      chunk.label.replaceAll(
        RegExp(r'\s*\(p\.\s*\d+(?:-\d+)?\)\s*$', caseSensitive: false),
        '',
      ),
    );
    return label.toLowerCase();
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

  void _debugStructuredResult(
    AiResult result, {
    required String origin,
  }) {
    if (!kDebugMode) return;
    switch (result.action) {
      case AiAction.generateNoteFromSource:
        debugPrint(
            '[ai.note] origin=$origin final_title=${result.title ?? ''}');
        debugPrint(
          '[ai.note] origin=$origin concept_summary=${StudyContentHeuristics.openingExcerpt(result.summary ?? '', maxChars: 900)}',
        );
        break;
      case AiAction.generateFlashcards:
        debugPrint(
          '[ai.flashcards] origin=$origin fronts=${result.flashcards.map((card) => card.prompt).join(' || ')}',
        );
        break;
      case AiAction.generateQuiz:
        debugPrint(
          '[ai.quiz] origin=$origin prompts=${result.quizQuestions.map((question) => question.prompt).join(' || ')}',
        );
        break;
      case AiAction.generateFeynmanExplanation:
        debugPrint(
          '[ai.feynman] origin=$origin simple_explanation=${StudyContentHeuristics.openingExcerpt(result.feynmanOutput?.simpleExplanation ?? result.text, maxChars: 1200)}',
        );
        break;
      case AiAction.summarizeText:
      case AiAction.simplifyText:
      case AiAction.suggestTitle:
      case AiAction.explainText:
      case AiAction.askAboutNote:
      case AiAction.evaluateExplanation:
      case AiAction.coachFollowUp:
      case AiAction.generateReviewPlan:
        break;
    }
  }

  void _debugQualityRejection(AiAction action, String reason) {
    if (!kDebugMode) return;
    debugPrint('[ai.${action.cacheKey}] quality_rejection=$reason');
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

class _FallbackEvidence {
  const _FallbackEvidence({
    required this.prompt,
    required this.answer,
  });

  final String prompt;
  final String answer;
}

class _SourceChunkMatch {
  const _SourceChunkMatch({
    required this.chunk,
    required this.score,
  });

  final SourceChunk chunk;
  final double score;
}

class _SourceCoverageAccumulator {
  final Set<String> chunkIds = <String>{};
  final Map<String, int> pageHits = <String, int>{};
  final Map<String, int> headingHits = <String, int>{};

  void record(SourceChunk chunk) {
    chunkIds.add(chunk.id);
    final pageKey = chunk.pageStart?.toString() ?? chunk.pageEnd?.toString();
    if (pageKey != null && pageKey.isNotEmpty) {
      pageHits.update(pageKey, (value) => value + 1, ifAbsent: () => 1);
    }
    final heading = StudyContentHeuristics.normalizeInlineText(
      chunk.label.replaceAll(
        RegExp(r'\s*\(p\.\s*\d+(?:-\d+)?\)\s*$', caseSensitive: false),
        '',
      ),
    );
    if (heading.isNotEmpty) {
      headingHits.update(heading.toLowerCase(), (value) => value + 1,
          ifAbsent: () => 1);
    }
  }

  int get mappedEvidenceCount {
    final pageCount = pageHits.values.fold<int>(0, (sum, value) => sum + value);
    if (pageCount > 0) return pageCount;
    return chunkIds.length;
  }

  double get dominantPageShare {
    if (pageHits.isEmpty) return 0.0;
    final total = pageHits.values.fold<int>(0, (sum, value) => sum + value);
    if (total == 0) return 0.0;
    final dominant = pageHits.values.reduce(math.max);
    return dominant / total;
  }

  int get distinctHeadings => headingHits.length;
}

const Set<String> _sourceMatchStopWords = <String>{
  'abstract',
  'approach',
  'card',
  'chunk',
  'concept',
  'definition',
  'document',
  'evidence',
  'excerpt',
  'idea',
  'main',
  'mini',
  'note',
  'page',
  'question',
  'quiz',
  'result',
  'section',
  'snippet',
  'source',
  'summary',
  'this',
};
