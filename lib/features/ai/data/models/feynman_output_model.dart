import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';

class FeynmanOutputPayloadModel {
  const FeynmanOutputPayloadModel({required this.output});

  final FeynmanOutput output;

  factory FeynmanOutputPayloadModel.fromJson(Map<String, dynamic> json) {
    return FeynmanOutputPayloadModel(
      output: FeynmanOutput(
        simpleExplanation: json['simple_explanation']?.toString().trim() ?? '',
        keyConcepts: _stringList(json['key_concepts']),
        misunderstandings: _stringList(json['misunderstandings']),
        knowledgeGaps: _stringList(json['knowledge_gaps']),
        checkQuestions: _stringList(json['check_questions']),
        nextStep: json['next_step']?.toString().trim() ?? '',
      ),
    );
  }

  static List<String> _stringList(dynamic raw) {
    return raw is List
        ? raw
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList(growable: false)
        : const <String>[];
  }
}
