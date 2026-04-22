import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/ai/application/ai_orchestration_service.dart';
import 'package:ogrenme_ui_clone/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';

enum AiActionStatus { idle, loading, success, failure }

class AiActionController extends ChangeNotifier {
  AiActionController({
    AiRepository? repository,
    AiOrchestrationService? orchestrator,
  })  : _repository = repository ?? AiRepositoryImpl.instance,
        _orchestrator = orchestrator ??
            AiOrchestrationService(
              repository: repository ?? AiRepositoryImpl.instance,
            );

  final AiRepository _repository;
  final AiOrchestrationService _orchestrator;

  AiActionStatus _status = AiActionStatus.idle;
  AiAction? _runningAction;
  AiResult? _result;
  AiFailure? _failure;

  AiActionStatus get status => _status;
  AiAction? get runningAction => _runningAction;
  AiResult? get result => _result;
  AiFailure? get failure => _failure;
  bool get isLoading => _status == AiActionStatus.loading;

  Future<AiResult?> summarizeText(String text) {
    return _execute(
      AiAction.summarizeText,
      () => _repository.summarizeText(text: text),
    );
  }

  Future<AiResult?> simplifyText(String text) {
    return _execute(
      AiAction.simplifyText,
      () => _repository.simplifyText(text: text),
    );
  }

  Future<AiResult?> suggestTitle(String text) {
    return _execute(
      AiAction.suggestTitle,
      () => _repository.suggestTitle(text: text),
    );
  }

  Future<AiResult?> explainText({
    required String text,
    String? title,
  }) {
    return _execute(
      AiAction.explainText,
      () => _repository.explainText(text: text, title: title),
    );
  }

  Future<AiResult?> generateQuiz({
    required String text,
    String? title,
  }) {
    return _execute(
      AiAction.generateQuiz,
      () => _repository.generateQuiz(text: text, title: title),
    );
  }

  Future<AiResult?> generateFlashcards({
    required String text,
    String? title,
  }) {
    return _execute(
      AiAction.generateFlashcards,
      () => _repository.generateFlashcards(text: text, title: title),
    );
  }

  Future<AiResult?> generateFeynmanExplanationFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) {
    return _execute(
      AiAction.generateFeynmanExplanation,
      () async {
        final output = await _orchestrator.generateFeynmanExplanationFromNote(
          context: context,
          responseLanguage: responseLanguage,
        );
        return AiResult(
          action: AiAction.generateFeynmanExplanation,
          text: output.simpleExplanation,
          feynmanOutput: output,
        );
      },
    );
  }

  Future<AiResult?> askAboutNote({
    required String note,
    required String question,
    List<String> history = const <String>[],
  }) {
    return _execute(
      AiAction.askAboutNote,
      () => _repository.askAboutNote(
        note: note,
        question: question,
        history: history,
      ),
    );
  }

  Future<AiResult?> _execute(
    AiAction action,
    Future<AiResult> Function() task,
  ) async {
    if (isLoading) return null;
    _status = AiActionStatus.loading;
    _runningAction = action;
    _failure = null;
    notifyListeners();

    try {
      final result = await task();
      _result = result;
      _status = AiActionStatus.success;
      return result;
    } on AiFailure catch (failure) {
      _failure = failure;
      _status = AiActionStatus.failure;
      return null;
    } catch (error) {
      _failure = AiUnknownFailure(error.toString());
      _status = AiActionStatus.failure;
      return null;
    } finally {
      _runningAction = null;
      notifyListeners();
    }
  }
}
