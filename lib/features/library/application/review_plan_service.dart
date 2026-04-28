import 'package:shared_preferences/shared_preferences.dart';
import 'package:ogrenme_ui_clone/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

class ReviewPlanService {
  ReviewPlanService({AiRepository? repository})
      : _repository = repository ?? AiRepositoryImpl.instance;

  static final ReviewPlanService instance = ReviewPlanService();

  static const String _prefsPrefix = 'review_plan.';

  final AiRepository _repository;

  /// Generates an adaptive review plan for [note], optionally informed by
  /// detected gaps from a Feynman evaluation. Returns the plan text and
  /// persists it locally keyed by note ID.
  Future<String> generateForNote(
    LibraryWork note, {
    AiEvaluation? evaluation,
  }) async {
    final context = NoteContext.fromLibraryWork(note);
    final gapSummary = _buildGapSummary(evaluation);
    final lang = LocaleController.instance.locale.languageCode;

    try {
      final result = await _repository.generateReviewPlan(
        context: context,
        gapSummary: gapSummary,
        responseLanguage: lang,
      );
      final plan = result.text.trim();
      if (plan.isNotEmpty) {
        await _save(note.id, plan);
      }
      return plan;
    } on AiFailure {
      rethrow;
    }
  }

  Future<String?> loadForNote(String noteId) async {
    final prefs = await SharedPreferences.getInstance();
    final scoped = await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );
    return scoped.getString('$_prefsPrefix$noteId');
  }

  Future<void> clearForNote(String noteId) async {
    final prefs = await SharedPreferences.getInstance();
    final scoped = await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );
    await scoped.remove('$_prefsPrefix$noteId');
  }

  Future<void> _save(String noteId, String plan) async {
    final prefs = await SharedPreferences.getInstance();
    final scoped = await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );
    await scoped.setString('$_prefsPrefix$noteId', plan);
  }

  String _buildGapSummary(AiEvaluation? evaluation) {
    if (evaluation == null || evaluation.gaps.isEmpty) return '';
    return evaluation.gaps.map((g) => g.title).join('; ');
  }
}
