import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/text/study_content_heuristics.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

class LongDocumentSynthesis {
  final String globalSummary;
  final List<String> conceptList;
  final List<String> sectionMap;
  final List<String> learningGoals;
  final List<String> conceptGraph;

  const LongDocumentSynthesis({
    required this.globalSummary,
    required this.conceptList,
    required this.sectionMap,
    required this.learningGoals,
    required this.conceptGraph,
  });
}

class ChunkSelectionResult {
  const ChunkSelectionResult({
    required this.totalChunkCount,
    required this.eligibleChunkCount,
    required this.selectedChunks,
    required this.selectedIndexes,
    required this.selectedScores,
    required this.selectedPages,
    required this.selectedSections,
    required this.pageDistribution,
    required this.usedSimilarityScoring,
    this.queryPreview = '',
    this.constraintNote = '',
  });

  final int totalChunkCount;
  final int eligibleChunkCount;
  final List<SourceChunk> selectedChunks;
  final List<int> selectedIndexes;
  final List<double> selectedScores;
  final List<String> selectedPages;
  final List<String> selectedSections;
  final Map<String, int> pageDistribution;
  final bool usedSimilarityScoring;
  final String queryPreview;
  final String constraintNote;

  List<String> debugLines() {
    return <String>[
      '[chunk] total=$totalChunkCount',
      '[chunk] eligible=$eligibleChunkCount',
      '[chunk] selected=[${selectedChunks.map((chunk) => chunk.id).join(',')}]',
      '[chunk] indexes=[${selectedIndexes.join(',')}]',
      '[chunk] pages=[${selectedPages.join(',')}]',
      '[chunk] sections=[${selectedSections.join(' | ')}]',
      '[chunk] scores=[${selectedScores.map((score) => score.toStringAsFixed(3)).join(',')}]',
      '[chunk] page_distribution={${pageDistribution.entries.map((entry) => '${entry.key}:${entry.value}').join(', ')}}',
      '[chunk] similarity=${usedSimilarityScoring ? 'enabled' : 'disabled'}',
      if (queryPreview.trim().isNotEmpty) '[chunk] query=$queryPreview',
      if (constraintNote.trim().isNotEmpty)
        '[chunk] constraints=$constraintNote',
    ];
  }

  void debugPrintLines(String flow) {
    if (!kDebugMode) return;
    for (final line in debugLines()) {
      debugPrint('[$flow] $line');
    }
  }
}

class LongDocumentStudyPipeline {
  LongDocumentStudyPipeline._();

  static const String pipelineVersion = 'long_document_study_v1';
  static const String metadataPipelineKey = 'Study pipeline';
  static const String metadataChunkCountKey = 'Semantic chunk count';
  static const String metadataGlobalSummaryKey = 'Global summary';
  static const String metadataConceptListKey = 'Concept list';
  static const String metadataSectionMapKey = 'Section map';
  static const String metadataLearningGoalsKey = 'Learning goals';
  static const String metadataConceptGraphKey = 'Concept graph';

  static const int _minChunkWords = 375;
  static const int _targetChunkWords = 780;
  static const int _maxChunkWords = 1125;

  static List<SourceChunk> buildPdfChunks({
    required String transcript,
    required StudyContentProfile profile,
    String? abstractText,
    int? pageCount,
    List<String> pageTexts = const <String>[],
  }) {
    final pages = _pageUnits(
      transcript: transcript,
      pageCount: pageCount,
      pageTexts: pageTexts,
    );
    final sections = _extractSections(pages);
    final splitSections = <_SectionBlock>[];
    for (final section in sections) {
      splitSections.addAll(_splitOversizedSection(section));
    }
    final merged = _mergeSmallSections(splitSections);

    final chunks = <SourceChunk>[];
    for (int index = 0; index < merged.length; index++) {
      final section = merged[index];
      final text = _normalizeBlockText(section.text);
      if (text.isEmpty) continue;
      final concepts = _extractConcepts(
        [section.heading, text, profile.topic].join(' '),
        maxItems: 5,
      );
      final relations = _extractRelations(text);
      final pageStart = section.pageStart;
      final pageEnd = section.pageEnd;
      final label = _chunkLabel(
        heading: section.heading,
        index: chunks.length + 1,
        pageStart: pageStart,
        pageEnd: pageEnd,
      );
      chunks.add(
        SourceChunk(
          id: 'pdf_chunk_${chunks.length + 1}',
          label: label,
          text: text,
          pageStart: pageStart,
          pageEnd: pageEnd,
          kind: 'semantic_pdf',
          summary: _chunkSummary(
            text: text,
            concepts: concepts,
            relations: relations,
            pageStart: pageStart,
            pageEnd: pageEnd,
          ),
          concepts: concepts,
          relations: relations,
        ),
      );
    }

    if (chunks.isNotEmpty) return chunks;

    final fallbackText = transcript.trim().isEmpty
        ? 'No extractable PDF content was available.'
        : transcript.trim();
    final concepts = _extractConcepts(
      [abstractText ?? '', fallbackText, profile.topic].join(' '),
      maxItems: 5,
    );
    return <SourceChunk>[
      SourceChunk(
        id: 'pdf_chunk_1',
        label: 'PDF section 1',
        text: fallbackText,
        pageStart: pageCount == null || pageCount <= 0 ? null : 1,
        pageEnd: pageCount == null || pageCount <= 0 ? null : pageCount,
        kind: 'semantic_pdf',
        summary: _chunkSummary(
          text: fallbackText,
          concepts: concepts,
          relations: _extractRelations(fallbackText),
          pageStart: pageCount == null || pageCount <= 0 ? null : 1,
          pageEnd: pageCount == null || pageCount <= 0 ? null : pageCount,
        ),
        concepts: concepts,
        relations: _extractRelations(fallbackText),
      ),
    ];
  }

  static LongDocumentSynthesis buildSynthesis({
    required String titleHint,
    required String transcript,
    required StudyContentProfile profile,
    required List<SourceChunk> chunks,
    String? abstractText,
  }) {
    final conceptList = _uniqueSemantic(
      <String>[
        ...profile.architectureComponents,
        ...profile.technologiesTools,
        ...chunks.expand((chunk) => chunk.concepts),
        ..._extractConcepts(transcript, maxItems: 12),
      ],
      maxItems: 24,
    );
    final summaryCandidates = <String>[
      if ((abstractText ?? '').trim().isNotEmpty) abstractText!.trim(),
      if (profile.problem.isNotEmpty) profile.problem,
      if (profile.goal.isNotEmpty) profile.goal,
      if (profile.proposedApproach.isNotEmpty) profile.proposedApproach,
      ...profile.highlights,
      ...chunks.map((chunk) => _mainIdeaFromSummary(chunk.summary)),
    ];
    final globalSummary =
        _uniqueSemantic(summaryCandidates, maxItems: 4).join(' ').trim();
    final sectionMap = chunks
        .take(16)
        .map(
          (chunk) => [
            chunk.label,
            _mainIdeaFromSummary(chunk.summary),
          ].where((item) => item.trim().isNotEmpty).join(': '),
        )
        .where((line) => line.trim().isNotEmpty)
        .toList(growable: false);
    final learningGoals = _learningGoals(
      titleHint: titleHint,
      profile: profile,
      concepts: conceptList,
      chunks: chunks,
    );
    final conceptGraph = _uniqueSemantic(
      <String>[
        ...chunks.expand((chunk) => chunk.relations),
        if (profile.proposedApproach.isNotEmpty &&
            profile.technologiesTools.isNotEmpty)
          '${profile.proposedApproach} uses ${profile.technologiesTools.join(', ')}.',
        if (profile.problem.isNotEmpty && profile.proposedApproach.isNotEmpty)
          '${profile.proposedApproach} addresses ${profile.problem}.',
        if (profile.performanceEvaluation.isNotEmpty)
          'Evaluation: ${profile.performanceEvaluation}',
      ],
      maxItems: 18,
    );
    return LongDocumentSynthesis(
      globalSummary: globalSummary,
      conceptList: conceptList,
      sectionMap: sectionMap,
      learningGoals: learningGoals,
      conceptGraph: conceptGraph,
    );
  }

  static Map<String, String> metadataFor({
    required LongDocumentSynthesis synthesis,
    required List<SourceChunk> chunks,
  }) {
    return <String, String>{
      metadataPipelineKey: pipelineVersion,
      metadataChunkCountKey: chunks.length.toString(),
      if (synthesis.globalSummary.trim().isNotEmpty)
        metadataGlobalSummaryKey: synthesis.globalSummary.trim(),
      if (synthesis.conceptList.isNotEmpty)
        metadataConceptListKey: synthesis.conceptList.join(', '),
      if (synthesis.sectionMap.isNotEmpty)
        metadataSectionMapKey: synthesis.sectionMap.take(12).join(' | '),
      if (synthesis.learningGoals.isNotEmpty)
        metadataLearningGoalsKey: synthesis.learningGoals.take(8).join(' | '),
      if (synthesis.conceptGraph.isNotEmpty)
        metadataConceptGraphKey: synthesis.conceptGraph.take(12).join(' | '),
    };
  }

  static List<SourceChunk> selectDiverseChunks(
    List<SourceChunk> chunks, {
    int targetCount = 8,
    Set<String> avoidConcepts = const <String>{},
    String queryText = '',
    double maxSamePageShare = 0.5,
    int minDistinctChunks = 3,
  }) {
    return selectDiverseChunkSet(
      chunks,
      targetCount: targetCount,
      avoidConcepts: avoidConcepts,
      queryText: queryText,
      maxSamePageShare: maxSamePageShare,
      minDistinctChunks: minDistinctChunks,
    ).selectedChunks;
  }

  static ChunkSelectionResult selectDiverseChunkSet(
    List<SourceChunk> chunks, {
    int targetCount = 8,
    Set<String> avoidConcepts = const <String>{},
    String queryText = '',
    double maxSamePageShare = 0.5,
    int minDistinctChunks = 3,
  }) {
    final loweredAvoidConcepts = avoidConcepts
        .map((item) => item.toLowerCase().trim())
        .where((item) => item.isNotEmpty)
        .toSet();
    final queryTokens = _selectionTokens(queryText);
    final ranked = <_RankedChunk>[];
    for (int index = 0; index < chunks.length; index++) {
      final sanitized = _sanitizeChunkForSelection(chunks[index]);
      final combined = [
        sanitized.label,
        sanitized.summary,
        sanitized.text,
      ].join('\n');
      if (sanitized.text.trim().isEmpty ||
          StudyContentHeuristics.looksMetadataDriven(combined)) {
        continue;
      }
      ranked.add(
        _RankedChunk(
          chunk: sanitized,
          originalIndex: index,
          score: _chunkSelectionScore(
            chunk: sanitized,
            queryTokens: queryTokens,
            chunkIndex: index,
            totalChunks: chunks.length,
          ),
          sectionKey: _sectionKey(sanitized),
          primaryPage: _primaryPage(sanitized),
          concepts: sanitized.concepts
              .map((item) => item.toLowerCase().trim())
              .where((item) => item.isNotEmpty)
              .toSet(),
        ),
      );
    }

    if (ranked.isEmpty) {
      return ChunkSelectionResult(
        totalChunkCount: chunks.length,
        eligibleChunkCount: 0,
        selectedChunks: <SourceChunk>[],
        selectedIndexes: <int>[],
        selectedScores: <double>[],
        selectedPages: <String>[],
        selectedSections: <String>[],
        pageDistribution: <String, int>{},
        usedSimilarityScoring: false,
      );
    }

    ranked.sort((first, second) {
      final scoreDiff = second.score.compareTo(first.score);
      if (scoreDiff != 0) return scoreDiff;
      return first.originalIndex.compareTo(second.originalIndex);
    });

    final effectiveTarget = math.min(
      math.max(1, targetCount),
      ranked.length,
    );
    final selected = <_RankedChunk>[];
    final pageDistribution = <String, int>{};
    final usedSections = <String>{};
    final usedConcepts = Set<String>.from(loweredAvoidConcepts);
    var relaxedPageCap = false;

    bool tryAddCandidate(
      _RankedChunk candidate, {
      required bool requireNewPage,
      required bool requireNewSection,
      required bool requireFreshConcept,
      required bool enforcePageCap,
    }) {
      if (selected.length >= effectiveTarget ||
          selected.any((entry) => entry.chunk.id == candidate.chunk.id)) {
        return false;
      }
      final pageKey = _primaryPageKey(candidate.chunk);
      final hasNewPage =
          pageKey == '?' || !pageDistribution.containsKey(pageKey);
      final hasNewSection = candidate.sectionKey.isEmpty ||
          !usedSections.contains(candidate.sectionKey);
      final hasFreshConcept = candidate.concepts.isEmpty ||
          candidate.concepts.difference(usedConcepts).isNotEmpty;
      if (requireNewPage && !hasNewPage) return false;
      if (requireNewSection && !hasNewSection) return false;
      if (requireFreshConcept && !hasFreshConcept) return false;
      if (enforcePageCap &&
          !_wouldRespectPageCap(
            pageKey: pageKey,
            selectedCount: selected.length,
            pageDistribution: pageDistribution,
            maxSamePageShare: maxSamePageShare,
          )) {
        return false;
      }
      selected.add(candidate);
      pageDistribution.update(pageKey, (value) => value + 1, ifAbsent: () => 1);
      if (candidate.sectionKey.isNotEmpty) {
        usedSections.add(candidate.sectionKey);
      }
      usedConcepts.addAll(candidate.concepts);
      return true;
    }

    void fill({
      required bool requireNewPage,
      required bool requireNewSection,
      required bool requireFreshConcept,
      required bool enforcePageCap,
    }) {
      for (final candidate in ranked) {
        if (selected.length >= effectiveTarget) break;
        tryAddCandidate(
          candidate,
          requireNewPage: requireNewPage,
          requireNewSection: requireNewSection,
          requireFreshConcept: requireFreshConcept,
          enforcePageCap: enforcePageCap,
        );
      }
    }

    fill(
      requireNewPage: true,
      requireNewSection: true,
      requireFreshConcept: true,
      enforcePageCap: true,
    );
    fill(
      requireNewPage: true,
      requireNewSection: false,
      requireFreshConcept: true,
      enforcePageCap: true,
    );
    fill(
      requireNewPage: false,
      requireNewSection: true,
      requireFreshConcept: false,
      enforcePageCap: true,
    );
    fill(
      requireNewPage: false,
      requireNewSection: false,
      requireFreshConcept: false,
      enforcePageCap: true,
    );
    if (selected.length < effectiveTarget) {
      relaxedPageCap = true;
      fill(
        requireNewPage: false,
        requireNewSection: false,
        requireFreshConcept: false,
        enforcePageCap: false,
      );
    }

    selected.sort(
      (first, second) => first.originalIndex.compareTo(second.originalIndex),
    );
    final requiredDistinctChunks = math.min(
      math.max(1, minDistinctChunks),
      ranked.length,
    );
    final dominantPageShare = _dominantPageShare(
      pageDistribution,
      selected.length,
    );

    return ChunkSelectionResult(
      totalChunkCount: chunks.length,
      eligibleChunkCount: ranked.length,
      selectedChunks:
          selected.map((candidate) => candidate.chunk).toList(growable: false),
      selectedIndexes: selected
          .map((candidate) => candidate.originalIndex)
          .toList(growable: false),
      selectedScores:
          selected.map((candidate) => candidate.score).toList(growable: false),
      selectedPages: selected
          .map((candidate) => _pageRangeKey(candidate.chunk))
          .toList(growable: false),
      selectedSections: selected
          .map((candidate) => candidate.sectionKey.isEmpty
              ? candidate.chunk.label
              : candidate.sectionKey)
          .toList(growable: false),
      pageDistribution: Map<String, int>.from(pageDistribution),
      usedSimilarityScoring: queryTokens.isNotEmpty,
      queryPreview: queryText.trim().isEmpty
          ? ''
          : StudyContentHeuristics.openingExcerpt(queryText, maxChars: 180),
      constraintNote: [
        'min_distinct_chunks=$requiredDistinctChunks',
        'max_same_page=${(maxSamePageShare * 100).round()}%',
        if (relaxedPageCap) 'page_cap_relaxed=true',
        'dominant_page_share=${(dominantPageShare * 100).round()}%',
      ].join(', '),
    );
  }

  static double _chunkSelectionScore({
    required SourceChunk chunk,
    required Set<String> queryTokens,
    required int chunkIndex,
    required int totalChunks,
  }) {
    final chunkTokens = _selectionTokens(
      [
        chunk.label,
        chunk.summary,
        chunk.text,
        chunk.concepts.join(' '),
        chunk.relations.join(' '),
      ].join(' '),
    );
    final overlap =
        queryTokens.isEmpty ? 0.0 : _tokenOverlap(queryTokens, chunkTokens);
    final conceptBoost =
        math.min(0.24, chunk.concepts.length * 0.05).toDouble();
    final relationBoost =
        math.min(0.12, chunk.relations.length * 0.04).toDouble();
    final summaryBoost = chunk.summary.trim().isEmpty ? 0.0 : 0.08;
    final textWords = _words(chunk.text).length;
    final lengthBoost = math.min(0.12, textWords / 900).toDouble();
    final positionRatio =
        totalChunks <= 1 ? 0.5 : chunkIndex / math.max(1, totalChunks - 1);
    final middleDocumentBoost = 0.06 *
        (1 - ((positionRatio - 0.5).abs() * 2).clamp(0.0, 1.0).toDouble());
    final firstPagePenalty = _touchesPage(chunk, 1) ? 0.22 : 0.0;
    final openingPenalty = _sectionKey(chunk).contains('opening') ? 0.08 : 0.0;
    return (overlap * 1.8) +
        conceptBoost +
        relationBoost +
        summaryBoost +
        lengthBoost +
        middleDocumentBoost -
        firstPagePenalty -
        openingPenalty;
  }

  static SourceChunk _sanitizeChunkForSelection(SourceChunk chunk) {
    final cleanLabel = _cleanSelectionLabel(chunk.label);
    final cleanSummary = _cleanSelectionBlock(
      chunk.summary,
      dropSourcePageLine: true,
    );
    final cleanText = _cleanSelectionBlock(chunk.text);
    final cleanConcepts = chunk.concepts
        .map(_cleanSelectionLabel)
        .where((item) =>
            item.isNotEmpty &&
            !StudyContentHeuristics.looksLikeMetadataLine(item) &&
            !_looksLikePublicationBoilerplate(item))
        .toSet()
        .toList(growable: false);
    final cleanRelations = chunk.relations
        .map((item) => StudyContentHeuristics.normalizeInlineText(item))
        .where((item) =>
            item.isNotEmpty &&
            !StudyContentHeuristics.looksLikeMetadataLine(item) &&
            !_looksLikePublicationBoilerplate(item))
        .toSet()
        .toList(growable: false);
    return SourceChunk(
      id: chunk.id,
      label: cleanLabel.isEmpty ? chunk.label : cleanLabel,
      text: cleanText,
      pageStart: chunk.pageStart,
      pageEnd: chunk.pageEnd,
      kind: chunk.kind,
      summary: cleanSummary,
      concepts: cleanConcepts,
      relations: cleanRelations,
    );
  }

  static String _cleanSelectionLabel(String text) {
    final normalized = StudyContentHeuristics.normalizeInlineText(text);
    if (normalized.isEmpty) return '';
    final stripped = normalized.replaceAll(
      RegExp(r'\s*\(p\.\s*\d+(?:-\d+)?\)\s*$', caseSensitive: false),
      '',
    );
    if (_looksLikePublicationBoilerplate(stripped) ||
        StudyContentHeuristics.looksLikeMetadataLine(stripped)) {
      return '';
    }
    return stripped.trim();
  }

  static String _cleanSelectionBlock(
    String text, {
    bool dropSourcePageLine = false,
  }) {
    final output = <String>[];
    final seen = <String>{};
    for (final rawLine
        in StudyContentHeuristics.normalizeMultilineText(text).split('\n')) {
      final line = StudyContentHeuristics.normalizeInlineText(rawLine);
      final lower = line.toLowerCase();
      if (line.isEmpty ||
          StudyContentHeuristics.looksLikeMetadataLine(line) ||
          _looksLikePublicationBoilerplate(line)) {
        continue;
      }
      if (dropSourcePageLine && lower.startsWith('source page:')) {
        continue;
      }
      if (!seen.add(lower)) continue;
      output.add(line);
    }
    return output.join('\n').trim();
  }

  static bool _looksLikePublicationBoilerplate(String text) {
    final normalized = StudyContentHeuristics.normalizeInlineText(text);
    if (normalized.isEmpty) return false;
    final wordCount = normalized
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
    if (wordCount > 22) return false;
    return RegExp(
      r'\b(journal|university|universitesi|universite|faculty|department|institute|college|publication|issn|isbn|doi|e-mail|email|correspondence|received|accepted|published|available online|all rights reserved|copyright|page count)\b',
      caseSensitive: false,
    ).hasMatch(normalized);
  }

  static Set<String> _selectionTokens(String text) {
    return text
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9#+.-]+'))
        .where((token) => token.length >= 3)
        .where((token) => !_selectionStopWords.contains(token))
        .toSet();
  }

  static double _tokenOverlap(Set<String> first, Set<String> second) {
    if (first.isEmpty || second.isEmpty) return 0.0;
    final shared = first.intersection(second).length.toDouble();
    final minSize = math.min(first.length, second.length).toDouble();
    return minSize == 0 ? 0.0 : shared / minSize;
  }

  static bool _wouldRespectPageCap({
    required String pageKey,
    required int selectedCount,
    required Map<String, int> pageDistribution,
    required double maxSamePageShare,
  }) {
    if (pageKey == '?') return true;
    final nextCount = selectedCount + 1;
    final nextPageCount = (pageDistribution[pageKey] ?? 0) + 1;
    final nextShare = nextPageCount / nextCount;
    if (nextCount < 3) return true;
    return nextShare <= maxSamePageShare;
  }

  static double _dominantPageShare(
    Map<String, int> pageDistribution,
    int totalSelected,
  ) {
    if (pageDistribution.isEmpty || totalSelected <= 0) return 0.0;
    final dominantCount = pageDistribution.values.reduce(math.max);
    return dominantCount / totalSelected;
  }

  static int? _primaryPage(SourceChunk chunk) {
    return chunk.pageStart ?? chunk.pageEnd;
  }

  static bool _touchesPage(SourceChunk chunk, int page) {
    final start = chunk.pageStart;
    final end = chunk.pageEnd;
    if (start == null && end == null) return false;
    return page >= (start ?? end ?? page) && page <= (end ?? start ?? page);
  }

  static String _primaryPageKey(SourceChunk chunk) {
    final page = _primaryPage(chunk);
    return page == null ? '?' : page.toString();
  }

  static String _pageRangeKey(SourceChunk chunk) {
    final start = chunk.pageStart;
    final end = chunk.pageEnd;
    if (start == null && end == null) return '?';
    final resolvedStart = start ?? end ?? 0;
    final resolvedEnd = end ?? start ?? resolvedStart;
    return '$resolvedStart-$resolvedEnd';
  }

  static String _sectionKey(SourceChunk chunk) {
    final cleanLabel = _cleanSelectionLabel(chunk.label);
    if (cleanLabel.isEmpty) return '';
    return cleanLabel.toLowerCase();
  }

  static List<String> _learningGoals({
    required String titleHint,
    required StudyContentProfile profile,
    required List<String> concepts,
    required List<SourceChunk> chunks,
  }) {
    final goals = <String>[
      if (profile.problem.isNotEmpty)
        'Explain the problem the document addresses.',
      if (profile.goal.isNotEmpty) 'State the document objective clearly.',
      if (profile.proposedApproach.isNotEmpty)
        'Describe the proposed approach and why it matters.',
      if (profile.architectureComponents.isNotEmpty)
        'Identify the architecture or components and their roles.',
      if (profile.technologiesTools.isNotEmpty)
        'Connect the named technologies or tools to the approach.',
      if (profile.performanceEvaluation.isNotEmpty)
        'Interpret the result or evaluation evidence.',
      if (profile.conclusion.isNotEmpty)
        'Summarize the conclusion without relying on file metadata.',
      ...concepts.take(4).map((concept) => 'Explain $concept in context.'),
    ];
    if (goals.isEmpty) {
      final topic = titleHint.trim().isEmpty ? 'the document' : titleHint;
      goals.add('Explain the main ideas of $topic from multiple sections.');
    }
    return _uniqueSemantic(goals, maxItems: 8);
  }

  static List<int> _representativeIndexes(
    int length, {
    required int targetCount,
  }) {
    if (length <= targetCount) {
      return List<int>.generate(length, (index) => index);
    }
    final indexes = <int>{0, length - 1};
    for (int slot = 1; indexes.length < targetCount; slot++) {
      final index = ((slot * (length - 1)) / (targetCount - 1)).round();
      indexes.add(index.clamp(0, length - 1).toInt());
    }
    return indexes.toList()..sort();
  }

  static List<_PageUnit> _pageUnits({
    required String transcript,
    required int? pageCount,
    required List<String> pageTexts,
  }) {
    final cleanPages = <_PageUnit>[];
    for (int index = 0; index < pageTexts.length; index++) {
      final text = StudyContentHeuristics.normalizeMultilineText(
        pageTexts[index],
      );
      if (text.trim().isEmpty) continue;
      cleanPages.add(_PageUnit(page: index + 1, text: text));
    }
    if (cleanPages.isNotEmpty) return cleanPages;

    final normalized =
        StudyContentHeuristics.normalizeMultilineText(transcript);
    if (normalized.trim().isEmpty) return const <_PageUnit>[];
    return <_PageUnit>[_PageUnit(page: 1, text: normalized)];
  }

  static List<_SectionBlock> _extractSections(List<_PageUnit> pages) {
    final sections = <_SectionBlock>[];
    var heading = 'Opening';
    var lines = <String>[];
    int? pageStart;
    int? pageEnd;

    void flush() {
      final text = _normalizeBlockText(lines.join('\n'));
      if (text.isEmpty) {
        lines = <String>[];
        return;
      }
      sections.add(
        _SectionBlock(
          heading: heading,
          text: heading == 'Opening' ? text : '$heading\n$text',
          pageStart: pageStart ?? pageEnd ?? 1,
          pageEnd: pageEnd ?? pageStart ?? 1,
        ),
      );
      lines = <String>[];
      pageStart = null;
      pageEnd = null;
    }

    for (final page in pages) {
      final pageLines = StudyContentHeuristics.normalizeMultilineText(
        page.text,
      ).split('\n');
      for (final rawLine in pageLines) {
        final line = StudyContentHeuristics.normalizeInlineText(rawLine);
        if (line.isEmpty) continue;
        if (_looksLikeHeading(line)) {
          flush();
          heading = line;
          pageStart = page.page;
          pageEnd = page.page;
          continue;
        }
        pageStart ??= page.page;
        pageEnd = page.page;
        lines.add(line);
      }
    }
    flush();
    return sections;
  }

  static List<_SectionBlock> _splitOversizedSection(_SectionBlock section) {
    final words = _words(section.text);
    if (words.length <= _maxChunkWords) return <_SectionBlock>[section];
    final chunks = <_SectionBlock>[];
    for (int start = 0; start < words.length; start += _targetChunkWords) {
      final slice = words.skip(start).take(_targetChunkWords).join(' ');
      if (slice.trim().isEmpty) continue;
      chunks.add(
        _SectionBlock(
          heading: section.heading,
          text: slice,
          pageStart: section.pageStart,
          pageEnd: section.pageEnd,
        ),
      );
    }
    return chunks;
  }

  static List<_SectionBlock> _mergeSmallSections(List<_SectionBlock> input) {
    if (input.isEmpty) return const <_SectionBlock>[];
    final output = <_SectionBlock>[];
    _SectionBlock? pending;
    for (final section in input) {
      final current = pending;
      if (current == null) {
        pending = section;
        continue;
      }
      final currentWords = _words(current.text).length;
      final nextWords = _words(section.text).length;
      if (currentWords < _minChunkWords &&
          currentWords + nextWords <= _maxChunkWords) {
        pending = _SectionBlock(
          heading: current.heading == 'Opening' && section.heading != 'Opening'
              ? section.heading
              : current.heading,
          text: '${current.text}\n\n${section.text}',
          pageStart: current.pageStart,
          pageEnd: section.pageEnd,
        );
      } else {
        output.add(current);
        pending = section;
      }
    }
    if (pending != null) output.add(pending);
    return output;
  }

  static bool _looksLikeHeading(String line) {
    final normalized = StudyContentHeuristics.normalizeInlineText(line);
    if (normalized.length > 120) return false;
    if (StudyContentHeuristics.looksLikeMetadataLine(normalized)) return false;
    final lower = normalized.toLowerCase();
    if (RegExp(
      r'^(abstract|summary|introduction|background|related work|method|methods|methodology|approach|architecture|implementation|experiment|experiments|evaluation|results|discussion|conclusion|future work|references|appendix)\b',
    ).hasMatch(lower)) {
      return true;
    }
    if (RegExp(r'^\d+(\.\d+)*\s+[A-Z][A-Za-z0-9 ,:/()#.+-]{2,}$')
        .hasMatch(normalized)) {
      return true;
    }
    final words = normalized.split(RegExp(r'\s+'));
    if (words.length <= 8 &&
        normalized == normalized.toUpperCase() &&
        RegExp(r'[A-Z]{3,}').hasMatch(normalized)) {
      return true;
    }
    return false;
  }

  static String _chunkLabel({
    required String heading,
    required int index,
    required int? pageStart,
    required int? pageEnd,
  }) {
    final cleanHeading = StudyContentHeuristics.normalizeInlineText(heading);
    final title = cleanHeading.isEmpty || cleanHeading == 'Opening'
        ? 'PDF section $index'
        : _clip(cleanHeading, 64);
    final pageLabel = _pageLabel(pageStart, pageEnd);
    return pageLabel.isEmpty ? title : '$title ($pageLabel)';
  }

  static String _chunkSummary({
    required String text,
    required List<String> concepts,
    required List<String> relations,
    required int? pageStart,
    required int? pageEnd,
  }) {
    final highlights = StudyContentHeuristics.buildSemanticHighlights(
      text,
      maxItems: 3,
    );
    final mainIdea = highlights.isNotEmpty ? highlights.first : _excerpt(text);
    final method = _firstSentenceMatching(
      text,
      RegExp(
        r'\b(method|approach|framework|pipeline|architecture|uses|using|combines|processes)\b',
        caseSensitive: false,
      ),
    );
    final result = _firstSentenceMatching(
      text,
      RegExp(
        r'\b(result|evaluation|performance|accuracy|latency|improves|outperforms|finding|conclusion)\b',
        caseSensitive: false,
      ),
    );
    final definition = _firstSentenceMatching(
      text,
      RegExp(
        r'\b(is defined as|refers to|means|is a|are a|consists of)\b',
        caseSensitive: false,
      ),
    );
    return <String>[
      'Main idea: $mainIdea',
      if (concepts.isNotEmpty) 'Key concepts: ${concepts.join(', ')}',
      if (method.isNotEmpty) 'Method: ${_clip(method, 180)}',
      if (result.isNotEmpty &&
          !StudyContentHeuristics.areSemanticallySimilar(result, method))
        'Result: ${_clip(result, 180)}',
      if (definition.isNotEmpty) 'Definition: ${_clip(definition, 180)}',
      if (relations.isNotEmpty) 'Relations: ${relations.take(2).join(' | ')}',
      if (_pageLabel(pageStart, pageEnd).isNotEmpty)
        'Source page: ${_pageLabel(pageStart, pageEnd)}',
    ].join('\n');
  }

  static String _mainIdeaFromSummary(String summary) {
    final match =
        RegExp(r'Main idea:\s*(.+)', caseSensitive: false).firstMatch(summary);
    if (match != null) {
      return StudyContentHeuristics.normalizeInlineText(match.group(1) ?? '');
    }
    return _excerpt(summary);
  }

  static List<String> _extractConcepts(String text, {required int maxItems}) {
    final concepts = <String>[];
    final seen = <String>{};

    void add(String value) {
      final cleaned = StudyContentHeuristics.normalizeInlineText(
        value.replaceAll(RegExp(r'^[^A-Za-z0-9#+.-]+|[^A-Za-z0-9#+.-]+$'), ''),
      );
      if (cleaned.length < 3 ||
          StudyContentHeuristics.looksLikeMetadataLine(cleaned) ||
          StudyContentHeuristics.isGenericStudyPhrase(cleaned)) {
        return;
      }
      final lower = cleaned.toLowerCase();
      if (_conceptStopWords.contains(lower) || !seen.add(lower)) return;
      if (concepts.any(
        (existing) => StudyContentHeuristics.areSemanticallySimilar(
          existing,
          cleaned,
          threshold: 0.76,
        ),
      )) {
        return;
      }
      concepts.add(_smartConceptLabel(cleaned));
    }

    for (final term in StudyContentHeuristics.extractTechnologyTerms(
      text,
      maxItems: maxItems,
    )) {
      add(term);
      if (concepts.length >= maxItems) return concepts;
    }

    for (final match in RegExp(
      r'\b[A-Z][A-Za-z0-9#+.-]{2,}(?:\s+[A-Z][A-Za-z0-9#+.-]{2,}){0,3}\b',
    ).allMatches(text)) {
      add(match.group(0) ?? '');
      if (concepts.length >= maxItems) return concepts;
    }

    for (final sentence in _sentences(text).take(8)) {
      for (final keyword in _domainKeywords) {
        final match = RegExp(
          '\\b([A-Za-z][A-Za-z0-9#+.-]*(?:\\s+[A-Za-z][A-Za-z0-9#+.-]*){0,2}\\s+$keyword)\\b',
          caseSensitive: false,
        ).firstMatch(sentence);
        if (match != null) {
          add(match.group(1) ?? '');
          if (concepts.length >= maxItems) return concepts;
        }
      }
    }

    final fingerprint = StudyContentHeuristics.semanticFingerprint(
      text,
      maxTerms: maxItems * 2,
    );
    for (final token in fingerprint.split(' ')) {
      add(token);
      if (concepts.length >= maxItems) break;
    }
    return concepts;
  }

  static List<String> _extractRelations(String text) {
    final relations = <String>[];
    for (final sentence in _sentences(text)) {
      if (!RegExp(
        r'\b(uses?|using|combines?|improves?|supports?|detects?|processes?|evaluates?|compares?|depends|requires|reduces|increases|addresses|proposes|enables|feeds|produces)\b',
        caseSensitive: false,
      ).hasMatch(sentence)) {
        continue;
      }
      final cleaned = _clip(sentence, 170);
      if (relations.any(
        (existing) => StudyContentHeuristics.areSemanticallySimilar(
          existing,
          cleaned,
        ),
      )) {
        continue;
      }
      relations.add(cleaned);
      if (relations.length == 4) break;
    }
    return relations;
  }

  static String _firstSentenceMatching(String text, RegExp pattern) {
    for (final sentence in _sentences(text)) {
      if (pattern.hasMatch(sentence) &&
          !StudyContentHeuristics.looksLikeMetadataLine(sentence)) {
        return sentence;
      }
    }
    return '';
  }

  static List<String> _uniqueSemantic(
    Iterable<String> input, {
    required int maxItems,
  }) {
    final output = <String>[];
    for (final item in input) {
      final normalized = StudyContentHeuristics.normalizeInlineText(item);
      if (normalized.isEmpty ||
          StudyContentHeuristics.looksLikeMetadataLine(normalized) ||
          StudyContentHeuristics.isGenericStudyPhrase(normalized) ||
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

  static List<String> _sentences(String text) {
    final normalized = StudyContentHeuristics.normalizeInlineText(text);
    if (normalized.isEmpty) return const <String>[];
    return normalized
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map(StudyContentHeuristics.normalizeInlineText)
        .where((sentence) => sentence.length >= 24)
        .where((sentence) =>
            !StudyContentHeuristics.looksLikeMetadataLine(sentence))
        .toList(growable: false);
  }

  static List<String> _words(String value) {
    return value
        .split(RegExp(r'\s+'))
        .map((word) => word.replaceAll(RegExp(r'^[^\w#+.-]+|[^\w#+.-]+$'), ''))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
  }

  static String _normalizeBlockText(String text) {
    final lines = StudyContentHeuristics.normalizeMultilineText(text)
        .split('\n')
        .map(StudyContentHeuristics.normalizeInlineText)
        .where((line) => line.isNotEmpty)
        .where((line) => !StudyContentHeuristics.looksLikeMetadataLine(line))
        .where((line) => !_looksLikePublicationBoilerplate(line))
        .toList(growable: false);
    return lines.join('\n').trim();
  }

  static String _pageLabel(int? pageStart, int? pageEnd) {
    if (pageStart == null && pageEnd == null) return '';
    if (pageStart != null && pageEnd != null && pageStart != pageEnd) {
      return 'p. $pageStart-$pageEnd';
    }
    return 'p. ${pageStart ?? pageEnd}';
  }

  static String _excerpt(String text, {int maxWords = 28}) {
    final words = _words(text);
    if (words.isEmpty) return '';
    final excerpt = words.take(maxWords).join(' ');
    return words.length > maxWords ? '$excerpt...' : excerpt;
  }

  static String _clip(String text, int maxLength) {
    final normalized = StudyContentHeuristics.normalizeInlineText(text);
    if (normalized.length <= maxLength) return normalized;
    return '${normalized.substring(0, maxLength - 3).trimRight()}...';
  }

  static String _smartConceptLabel(String text) {
    final trimmed = StudyContentHeuristics.normalizeInlineText(text);
    if (trimmed.toUpperCase() == trimmed && trimmed.length <= 8) {
      return trimmed;
    }
    return trimmed.split(RegExp(r'\s+')).map((word) {
      if (word.isEmpty) return word;
      if (word.toUpperCase() == word && word.length <= 8) return word;
      final lower = word.toLowerCase();
      return '${lower[0].toUpperCase()}${lower.substring(1)}';
    }).join(' ');
  }

  static const Set<String> _domainKeywords = <String>{
    'architecture',
    'component',
    'data',
    'detection',
    'evaluation',
    'framework',
    'method',
    'model',
    'network',
    'pipeline',
    'result',
    'service',
    'stream',
    'system',
    'technology',
  };

  static const Set<String> _conceptStopWords = <String>{
    'abstract',
    'approach',
    'conclusion',
    'discussion',
    'evaluation',
    'introduction',
    'method',
    'methods',
    'result',
    'results',
    'section',
    'study',
    'summary',
    'the',
    'this',
  };

  static const Set<String> _selectionStopWords = <String>{
    'abstract',
    'approach',
    'background',
    'chapter',
    'conclusion',
    'document',
    'figure',
    'introduction',
    'journal',
    'method',
    'methods',
    'note',
    'page',
    'paper',
    'pdf',
    'result',
    'results',
    'section',
    'study',
    'summary',
    'table',
    'topic',
  };
}

class _PageUnit {
  final int page;
  final String text;

  const _PageUnit({
    required this.page,
    required this.text,
  });
}

class _SectionBlock {
  final String heading;
  final String text;
  final int pageStart;
  final int pageEnd;

  const _SectionBlock({
    required this.heading,
    required this.text,
    required this.pageStart,
    required this.pageEnd,
  });
}

class _RankedChunk {
  const _RankedChunk({
    required this.chunk,
    required this.originalIndex,
    required this.score,
    required this.sectionKey,
    required this.primaryPage,
    required this.concepts,
  });

  final SourceChunk chunk;
  final int originalIndex;
  final double score;
  final String sectionKey;
  final int? primaryPage;
  final Set<String> concepts;
}
