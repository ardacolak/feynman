import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';

class FeynmanEvaluationPayloadModel {
  const FeynmanEvaluationPayloadModel({required this.evaluation});

  final AiEvaluation evaluation;

  factory FeynmanEvaluationPayloadModel.fromJson(Map<String, dynamic> json) {
    final clarityScore = _clampScore(json['clarity_score']);
    final completenessScore = _clampScore(json['completeness_score']);

    final rawStrengths = json['strengths'];
    final strengths = rawStrengths is List
        ? rawStrengths
            .map((e) => e.toString().trim())
            .where((s) => s.isNotEmpty)
            .toList(growable: false)
        : const <String>[];

    final rawGaps = json['gaps'];
    final gaps = rawGaps is List
        ? rawGaps
            .whereType<Map>()
            .map((g) => _gapFromJson(g.cast<String, dynamic>()))
            .where((g) => g.title.isNotEmpty)
            .toList(growable: false)
        : const <AiEvaluationGap>[];

    return FeynmanEvaluationPayloadModel(
      evaluation: AiEvaluation(
        clarityScore: clarityScore,
        completenessScore: completenessScore,
        strengths: strengths,
        gaps: gaps,
        coachMessage: json['coach_message']?.toString().trim() ?? '',
        nextStepHint: json['next_step_hint']?.toString().trim() ?? '',
      ),
    );
  }

  static AiEvaluationGap _gapFromJson(Map<String, dynamic> json) {
    return AiEvaluationGap(
      title: json['title']?.toString().trim() ?? '',
      detail: json['detail']?.toString().trim() ?? '',
      actionLabel: json['action_label']?.toString().trim() ?? '',
      rewriteHint: json['rewrite_hint']?.toString().trim() ?? '',
    );
  }

  static int _clampScore(dynamic raw) {
    if (raw is int) return raw.clamp(0, 100);
    final parsed = int.tryParse(raw?.toString() ?? '');
    return (parsed ?? 50).clamp(0, 100);
  }
}
