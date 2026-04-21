import 'dart:math' as math;

import 'package:ogrenme_ui_clone/features/ai/application/ai_orchestration_service.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

class AiRepositoryGenerationGateway implements GenerationGateway {
  AiRepositoryGenerationGateway({
    AiRepository? repository,
    AiOrchestrationService? orchestrator,
  }) : _orchestrator = orchestrator ??
            AiOrchestrationService(
              repository: repository ?? AiRepositoryImpl.instance,
            );

  final AiOrchestrationService _orchestrator;

  static const int _maxSourceChars = 10000;
  static const int _maxChunkChars = 900;
  static const int _maxChunks = 10;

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
      final result = await _orchestrator.generateNoteFromSource(
        sourceText: sourceText,
        sourceChunks: source.chunks
            .map((chunk) => chunk.text)
            .where((text) => text.trim().isNotEmpty)
            .toList(growable: false),
        sourceLabel: request.sourceLabel.trim().isEmpty
            ? null
            : request.sourceLabel.trim(),
        outputLanguage:
            request.outputLanguage == 'auto' ? null : request.outputLanguage,
      );

      final title = result.title.trim();
      final summary = result.summary.trim();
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
        noteBody: result.noteBody.trim().isNotEmpty ? result.noteBody : null,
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

    final chunks = _representativeChunks(source.chunks);
    if (chunks.isNotEmpty) {
      for (final chunk in chunks) {
        final text = chunk.text.trim();
        if (text.isEmpty) continue;
        final remaining = _maxSourceChars - buffer.length;
        if (remaining <= 0) break;
        final capped = _clipPreservingEdges(
          text,
          math.min(_maxChunkChars, remaining),
        );
        buffer.writeln('[${chunk.label}]');
        buffer.writeln(capped);
        buffer.writeln();
      }
    } else {
      buffer.write(_clipPreservingEdges(source.transcript, _maxSourceChars));
    }

    return buffer.toString().trim();
  }

  List<SourceChunk> _representativeChunks(List<SourceChunk> chunks) {
    final clean = chunks
        .where((chunk) => chunk.text.trim().isNotEmpty)
        .toList(growable: false);
    if (clean.length <= _maxChunks) return clean;

    final indexes = <int>{0, clean.length - 1};
    for (int slot = 1; indexes.length < _maxChunks; slot++) {
      final index = ((slot * (clean.length - 1)) / (_maxChunks - 1)).round();
      indexes.add(index.clamp(0, clean.length - 1).toInt());
    }
    final ordered = indexes.toList()..sort();
    return ordered.map((index) => clean[index]).toList(growable: false);
  }

  String _clipPreservingEdges(String text, int maxLength) {
    final trimmed = text.trim();
    if (trimmed.length <= maxLength) return trimmed;
    if (maxLength < 128) return trimmed.substring(0, maxLength).trim();
    final headLength = (maxLength * 0.72).round();
    final tailLength = maxLength - headLength;
    final head = trimmed.substring(0, headLength).trimRight();
    final tail = trimmed.substring(trimmed.length - tailLength).trimLeft();
    return '$head\n[...]\n$tail';
  }
}
