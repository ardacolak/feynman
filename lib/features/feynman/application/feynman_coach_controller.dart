import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

enum FeynmanSessionState {
  idle,
  evaluating,
  reviewed,
  coaching,
  planGenerating,
  planReady,
  error,
}

class FeynmanCoachController extends ChangeNotifier {
  FeynmanCoachController({
    required this.noteContext,
    AiRepository? repository,
  }) : _repository = repository ?? AiRepositoryImpl.instance;

  final NoteContext noteContext;
  final AiRepository _repository;

  FeynmanSessionState _state = FeynmanSessionState.idle;
  AiEvaluation? _evaluation;
  String? _coachReply;
  String? _reviewPlan;
  String? _errorMessage;
  final List<String> _history = [];

  FeynmanSessionState get state => _state;
  AiEvaluation? get evaluation => _evaluation;
  String? get coachReply => _coachReply;
  String? get reviewPlan => _reviewPlan;
  String? get errorMessage => _errorMessage;
  List<String> get history => List.unmodifiable(_history);

  String get _lang => LocaleController.instance.locale.languageCode;

  Future<void> evaluate(String userExplanation) async {
    _setState(FeynmanSessionState.evaluating);
    _evaluation = null;
    _errorMessage = null;
    try {
      final result = await _repository.evaluateExplanation(
        context: noteContext,
        userExplanation: userExplanation,
        responseLanguage: _lang,
      );
      _evaluation = result.evaluation;
      _history.add('Student: $userExplanation');
      if (result.evaluation != null) {
        _history.add('Coach: ${result.evaluation!.coachMessage}');
      }
      _setState(FeynmanSessionState.reviewed);
    } on AiFailure catch (e) {
      _errorMessage = e.message;
      _setState(FeynmanSessionState.error);
    }
  }

  Future<void> followUp(String userMessage) async {
    _setState(FeynmanSessionState.coaching);
    _coachReply = null;
    _errorMessage = null;
    try {
      final result = await _repository.coachFollowUp(
        context: noteContext,
        userMessage: userMessage,
        history: List.unmodifiable(_history),
        responseLanguage: _lang,
      );
      _coachReply = result.text;
      _history.add('Student: $userMessage');
      _history.add('Coach: ${result.text}');
      _setState(FeynmanSessionState.reviewed);
    } on AiFailure catch (e) {
      _errorMessage = e.message;
      _setState(FeynmanSessionState.error);
    }
  }

  Future<void> generateReviewPlan() async {
    _setState(FeynmanSessionState.planGenerating);
    _reviewPlan = null;
    _errorMessage = null;

    final gapSummary = _evaluation == null
        ? ''
        : _evaluation!.gaps.map((g) => g.title).join('; ');

    try {
      final result = await _repository.generateReviewPlan(
        context: noteContext,
        gapSummary: gapSummary,
        responseLanguage: _lang,
      );
      _reviewPlan = result.text;
      _setState(FeynmanSessionState.planReady);
    } on AiFailure catch (e) {
      _errorMessage = e.message;
      _setState(FeynmanSessionState.error);
    }
  }

  void reset() {
    _state = FeynmanSessionState.idle;
    _evaluation = null;
    _coachReply = null;
    _reviewPlan = null;
    _errorMessage = null;
    _history.clear();
    notifyListeners();
  }

  void _setState(FeynmanSessionState next) {
    _state = next;
    notifyListeners();
  }
}
