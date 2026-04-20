import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

class AiRepositoryGenerationGateway implements GenerationGateway {
  AiRepositoryGenerationGateway({AiRepository? repository})
      : _repository = repository ?? AiRepositoryImpl.instance;

  final AiRepository _repository;

  static const int _maxChunkChars = 260;
  static const int _maxChunks = 6;

  @override
  Future<GatewayGenerationPayload> generate({
    required GenerationRequest request,
    required IngestedSource source,
  }) async {
    final sourceText = _buildSourceText(source);
    if (sourceText.trim().isEmpty) {
      throw const GenerationFailureException(
        'Source text is empty — cannot generate note.',
      );
    }

    try {
      final result = await _repository.generateNoteFromSource(
        sourceText: sourceText,
        sourceLabel: request.sourceLabel.trim().isEmpty
            ? null
            : request.sourceLabel.trim(),
        outputLanguage: request.outputLanguage == 'auto'
            ? null
            : request.outputLanguage,
      );

      final title = result.title?.trim() ?? '';
      final summary = result.summary?.trim() ?? '';
      if (title.isEmpty) {
        throw const GenerationFailureException(
          'AI returned a note with no title.',
        );
      }

      return GatewayGenerationPayload(
        title: title,
        summary: summary,
        keyPoints: result.keyPoints,
        transcript: source.transcript,
        noteBody: result.text.trim().isNotEmpty ? result.text : null,
        metadata: {
          ...source.metadata,
          'Pipeline': 'ai_repository_generation',
        },
        citations: source.citations,
      );
    } on AiFailure catch (e) {
      throw GenerationFailureException(e.message);
    }
  }

  String _buildSourceText(IngestedSource source) {
    final buffer = StringBuffer();

    if (source.outline.isNotEmpty) {
      buffer.writeln('Key highlights:');
      for (final line in source.outline) {
        buffer.writeln('- $line');
      }
      buffer.writeln();
    }

    final chunks = source.chunks.take(_maxChunks).toList();
    if (chunks.isNotEmpty) {
      for (final chunk in chunks) {
        final text = chunk.text.trim();
        if (text.isEmpty) continue;
        final capped = text.length > _maxChunkChars
            ? text.substring(0, _maxChunkChars)
            : text;
        buffer.writeln(capped);
      }
    } else {
      buffer.write(source.transcript.trim());
    }

    return buffer.toString().trim();
  }
}
