class StudyContentProfile {
  const StudyContentProfile({
    required this.topic,
    required this.goal,
    required this.problem,
    required this.proposedApproach,
    required this.architectureComponents,
    required this.technologiesTools,
    required this.performanceEvaluation,
    required this.conclusion,
    required this.highlights,
    required this.isAcademicLike,
  });

  final String topic;
  final String goal;
  final String problem;
  final String proposedApproach;
  final List<String> architectureComponents;
  final List<String> technologiesTools;
  final String performanceEvaluation;
  final String conclusion;
  final List<String> highlights;
  final bool isAcademicLike;

  bool get hasAcademicStructure =>
      problem.isNotEmpty ||
      goal.isNotEmpty ||
      proposedApproach.isNotEmpty ||
      architectureComponents.isNotEmpty ||
      technologiesTools.isNotEmpty ||
      performanceEvaluation.isNotEmpty ||
      conclusion.isNotEmpty;

  List<String> toPromptLines() {
    final lines = <String>[];
    if (topic.isNotEmpty) {
      lines.add('Topic: $topic');
    }
    if (problem.isNotEmpty) {
      lines.add('Problem: $problem');
    }
    if (goal.isNotEmpty) {
      lines.add('Goal: $goal');
    }
    if (proposedApproach.isNotEmpty) {
      lines.add('Proposed approach: $proposedApproach');
    }
    if (architectureComponents.isNotEmpty) {
      lines.add(
        'Architecture/components: ${architectureComponents.join(', ')}',
      );
    }
    if (technologiesTools.isNotEmpty) {
      lines.add('Technologies/tools: ${technologiesTools.join(', ')}');
    }
    if (performanceEvaluation.isNotEmpty) {
      lines.add('Performance/evaluation: $performanceEvaluation');
    }
    if (conclusion.isNotEmpty) {
      lines.add('Conclusion: $conclusion');
    }
    for (final highlight in highlights.take(3)) {
      lines.add('Highlight: $highlight');
    }
    return lines;
  }
}

class StudyContentHeuristics {
  StudyContentHeuristics._();

  static const Set<String> _semanticStopWords = <String>{
    'a',
    'an',
    'and',
    'are',
    'as',
    'at',
    'be',
    'by',
    'for',
    'from',
    'how',
    'in',
    'into',
    'is',
    'it',
    'its',
    'of',
    'on',
    'or',
    'that',
    'the',
    'their',
    'this',
    'to',
    'uses',
    'using',
    'what',
    'when',
    'which',
    'with',
    'your',
    'bir',
    'bu',
    'icin',
    'ile',
    've',
    'da',
    'de',
    'veya',
  };

  static const Set<String> _technologyLexicon = <String>{
    'api',
    'bert',
    'cnn',
    'cpu',
    'drools',
    'flink',
    'gpt',
    'gpu',
    'hadoop',
    'java',
    'kafka',
    'kubernetes',
    'llm',
    'mqtt',
    'mysql',
    'opencv',
    'postgresql',
    'python',
    'pytorch',
    'rabbitmq',
    'redis',
    'rest',
    'spark',
    'sql',
    'tensorflow',
    'transformer',
  };

  static const Set<String> _technologyFalsePositives = <String>{
    'architecture',
    'commerce',
    'complex',
    'conclusion',
    'detection',
    'event',
    'events',
    'infrastructure',
    'monitoring',
    'paper',
    'problem',
    'real-time',
    'result',
    'systems',
  };

  static String normalizeInlineText(String text) {
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String normalizeMultilineText(String text) {
    final normalized = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final lines = normalized
        .split('\n')
        .map(
          (line) => line.replaceAll(RegExp(r'[ \t\u00A0]+'), ' ').trim(),
        )
        .toList(growable: false);

    final output = <String>[];
    var previousBlank = false;
    for (final line in lines) {
      if (line.isEmpty) {
        if (!previousBlank && output.isNotEmpty) {
          output.add('');
        }
        previousBlank = true;
        continue;
      }
      output.add(line);
      previousBlank = false;
    }
    return output.join('\n').trim();
  }

  static bool looksLikeMetadataLine(String text) {
    final normalized = normalizeInlineText(text);
    if (normalized.isEmpty) return true;
    final lower = normalized.toLowerCase();
    final wordCount = normalized
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
    if (!_hasEnoughSignal(normalized) && RegExp(r'\d').hasMatch(normalized)) {
      return true;
    }
    if (RegExp(r'^\d[\d\s._:/-]*$').hasMatch(normalized)) {
      return true;
    }
    if (RegExp(
      r'\b[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}\b',
      caseSensitive: false,
    ).hasMatch(normalized)) {
      return true;
    }
    if (lower.contains('@') ||
        lower.contains('http://') ||
        lower.contains('https://') ||
        lower.contains('www.') ||
        lower.startsWith('journal of ') ||
        lower.startsWith('international journal') ||
        lower.startsWith('pamukkale universitesi') ||
        lower.startsWith('pamukkale university') ||
        lower.startsWith('proceedings of ') ||
        lower.contains('doi') ||
        lower.contains('issn') ||
        lower.contains('isbn') ||
        lower.contains('received ') ||
        lower.contains('accepted ') ||
        lower.contains('published ') ||
        lower.contains('publication info') ||
        lower.contains('publication information') ||
        lower.contains('available online') ||
        lower.contains('corresponding author') ||
        lower.contains('all rights reserved') ||
        lower.contains('copyright') ||
        lower.contains('e-mail') ||
        lower.contains('email') ||
        lower.contains('page count') ||
        lower.contains('page ') ||
        lower.contains('pages ') ||
        lower.contains('volume ') ||
        lower.contains('issue ')) {
      return true;
    }
    if (RegExp(
          r'\b(vol(?:ume)?|issue|no\.?|pp\.?|pages?)\b',
          caseSensitive: false,
        ).hasMatch(lower) &&
        RegExp(r'\d').hasMatch(lower)) {
      return true;
    }
    if (RegExp(
      r'^(file|size|pages|language|extraction|pipeline|local path|source type)\s*:',
      caseSensitive: false,
    ).hasMatch(normalized)) {
      return true;
    }
    if (wordCount <= 16 &&
        normalized.length <= 140 &&
        !RegExp(r'[.!?]').hasMatch(normalized) &&
        RegExp(
          r'\b(journal|university|universitesi|universite|faculty|department|institute|college|research article|review article|original article|publication)\b',
          caseSensitive: false,
        ).hasMatch(normalized)) {
      return true;
    }
    if (wordCount <= 18 &&
        normalized.length <= 160 &&
        RegExp(
          r'\b(doi\s*:?\s*10\.\d{4,9}/|issn\b|isbn\b|correspondence\b|received\b|accepted\b|published\b|available online\b|vol(?:ume)?\b|issue\b|pages?\b|pp\.)',
          caseSensitive: false,
        ).hasMatch(normalized)) {
      return true;
    }
    return false;
  }

  static bool looksLikeGarbageTitle(String text) {
    final normalized = normalizeInlineText(text);
    if (normalized.isEmpty) return true;
    if (looksLikeMetadataLine(normalized)) return true;
    final lower = normalized.toLowerCase();
    if (_isSectionLabel(lower)) return true;
    if (normalized.length < 8 || normalized.length > 180) return true;
    final signalChars = _signalCharCount(normalized);
    final digits = RegExp(r'\d').allMatches(normalized).length;
    final words = normalized
        .split(RegExp(r'\s+'))
        .where((word) => word.trim().isNotEmpty)
        .toList(growable: false);
    if (signalChars < 6) return true;
    if (words.length < 2) return true;
    if (digits > signalChars) return true;
    final totalSignal = signalChars + digits;
    if (totalSignal > 0 && digits / totalSignal > 0.35) return true;
    return false;
  }

  static bool looksMetadataDriven(String text) {
    final normalized = normalizeMultilineText(text);
    if (normalized.isEmpty) return true;
    final lines = normalized
        .split('\n')
        .map(normalizeInlineText)
        .where((line) => line.isNotEmpty)
        .take(8)
        .toList(growable: false);
    if (lines.isEmpty) return true;
    final metadataLines = lines.where(looksLikeMetadataLine).length;
    final metadataMentions = RegExp(
      r'\b(file|filename|page count|pages|metadata|journal|header|doi|issn|extraction|pipeline)\b',
      caseSensitive: false,
    ).allMatches(normalized).length;
    return metadataLines >= 2 ||
        (metadataMentions >= 3 &&
            semanticFingerprint(normalized, maxTerms: 6)
                    .split(' ')
                    .where((item) => item.isNotEmpty)
                    .length <
                4);
  }

  static bool isGenericStudyPhrase(String text) {
    final lower = normalizeInlineText(text).toLowerCase();
    if (lower.isEmpty) return true;
    return RegExp(
      r'(key idea|main takeaway|summari[sz]e|in one sentence|supported by the note|based on the note|from this note|study note|saved note|current note|file name|page count|metadata)',
      caseSensitive: false,
    ).hasMatch(lower);
  }

  static String semanticFingerprint(String text, {int maxTerms = 8}) {
    final tokens = _semanticTokens(text);
    if (tokens.isEmpty) return '';
    return tokens.take(maxTerms).join(' ');
  }

  static bool areSemanticallySimilar(
    String first,
    String second, {
    double threshold = 0.67,
  }) {
    final normalizedFirst = normalizeInlineText(first).toLowerCase();
    final normalizedSecond = normalizeInlineText(second).toLowerCase();
    if (normalizedFirst.isEmpty || normalizedSecond.isEmpty) {
      return false;
    }
    if (normalizedFirst == normalizedSecond) return true;

    final firstTokens = _semanticTokens(first).toSet();
    final secondTokens = _semanticTokens(second).toSet();
    if (firstTokens.isEmpty || secondTokens.isEmpty) {
      return normalizedFirst.contains(normalizedSecond) ||
          normalizedSecond.contains(normalizedFirst);
    }

    final intersection = firstTokens.intersection(secondTokens).length;
    final union = firstTokens.union(secondTokens).length;
    final overlap = intersection /
        (firstTokens.length < secondTokens.length
            ? firstTokens.length
            : secondTokens.length);
    final jaccard = union == 0 ? 0 : intersection / union;
    return overlap >= threshold || jaccard >= 0.55;
  }

  static String resolveTopicTitle({
    String? preferredTitle,
    String? summary,
    List<String> keyPoints = const <String>[],
    String? noteBody,
    String? transcript,
    required String fallback,
  }) {
    final directCandidate = _meaningfulTitle(preferredTitle);
    if (directCandidate != null) return directCandidate;

    final candidates = <String>[
      if ((summary ?? '').trim().isNotEmpty) summary!.trim(),
      ...keyPoints.where((point) => point.trim().isNotEmpty),
      if ((noteBody ?? '').trim().isNotEmpty) noteBody!.trim(),
      if ((transcript ?? '').trim().isNotEmpty) transcript!.trim(),
    ];
    for (final candidate in candidates) {
      final derived = _deriveTitleFromText(candidate);
      if (derived != null) return derived;
    }
    return fallback.trim().isEmpty ? 'Generated note' : fallback.trim();
  }

  static StudyContentProfile buildContentProfile({
    String? title,
    String? summary,
    List<String> keyPoints = const <String>[],
    String? noteBody,
    String? transcript,
    String? sourceKind,
  }) {
    final combined = normalizeMultilineText([
      if ((summary ?? '').trim().isNotEmpty) summary!.trim(),
      ...keyPoints.where((point) => point.trim().isNotEmpty),
      if ((noteBody ?? '').trim().isNotEmpty) noteBody!.trim(),
      if ((transcript ?? '').trim().isNotEmpty) transcript!.trim(),
    ].join('\n'));
    final sections = _extractAcademicSections(combined);
    final topic = resolveTopicTitle(
      preferredTitle: title,
      summary: summary,
      keyPoints: keyPoints,
      noteBody: noteBody,
      transcript: transcript,
      fallback: 'Generated note',
    );

    final abstractText = _sectionText(
      sections,
      const <String>['abstract', 'summary'],
    );
    final introductionText = _sectionText(
      sections,
      const <String>['introduction', 'opening'],
    );
    final problem = _firstMatchingSentence(
      <String>[
        abstractText,
        introductionText,
        combined,
      ],
      const <Pattern>[
        'problem',
        'challenge',
        'need',
        'difficulty',
        'focuses on',
        'addresses',
      ],
      fallback: _firstMeaningfulSentence(introductionText),
    );
    final goal = _firstMatchingSentence(
      <String>[
        abstractText,
        introductionText,
        combined,
      ],
      const <Pattern>[
        'presents',
        'proposes',
        'aims to',
        'aim',
        'investigates',
        'explores',
        'describes',
      ],
      fallback: _firstMeaningfulSentence(abstractText),
    );
    final proposedApproach = _firstMatchingSentence(
      <String>[
        _sectionText(
          sections,
          const <String>['approach', 'method', 'architecture', 'technology'],
        ),
        abstractText,
        combined,
      ],
      const <Pattern>[
        'approach',
        'method',
        'framework',
        'pipeline',
        'combine',
        'uses',
        'architecture',
      ],
    );
    final architectureSentence = _firstMatchingSentence(
      <String>[
        _sectionText(sections, const <String>['architecture', 'approach']),
        combined,
      ],
      const <Pattern>[
        'architecture',
        'component',
        'pipeline',
        'module',
        'system',
        'framework',
      ],
    );
    final technologies = extractTechnologyTerms(
      [
        _sectionText(sections, const <String>['technology']),
        architectureSentence,
        proposedApproach,
        combined,
      ].where((item) => item.trim().isNotEmpty).join('\n'),
      maxItems: 6,
    );
    final architectureComponents = _extractArchitectureComponents(
      architectureSentence: architectureSentence,
      combinedText: combined,
      technologies: technologies,
    );
    final performanceEvaluation = _firstMatchingSentence(
      <String>[
        _sectionText(sections, const <String>['evaluation', 'conclusion']),
        combined,
      ],
      const <Pattern>[
        'result',
        'evaluation',
        'performance',
        'accuracy',
        'latency',
        'improves',
        'outperforms',
        'experiments',
        'findings',
      ],
    );
    final conclusion = _firstMatchingSentence(
      <String>[
        _sectionText(sections, const <String>['conclusion']),
        combined,
      ],
      const <Pattern>[
        'conclusion',
        'in summary',
        'overall',
        'future work',
        'therefore',
      ],
      fallback: _lastMeaningfulSentence(combined),
    );
    final highlights = buildSemanticHighlights(
      combined,
      preferredLeadText: [
        abstractText,
        goal,
        proposedApproach,
      ].where((item) => item.trim().isNotEmpty).join(' '),
      maxItems: sourceKind == 'pdf' ? 5 : 3,
    );
    final academicSignals = sourceKind == 'pdf' ||
        sections.keys.any(
          (key) =>
              key != 'opening' &&
              key != 'summary' &&
              key != 'references' &&
              key != 'keywords',
        ) ||
        RegExp(
          r'\b(abstract|method|results|conclusion|evaluation|architecture|dataset|experiment|study|paper)\b',
          caseSensitive: false,
        ).hasMatch(combined);

    return StudyContentProfile(
      topic: topic,
      goal: normalizeInlineText(goal),
      problem: normalizeInlineText(problem),
      proposedApproach: normalizeInlineText(proposedApproach),
      architectureComponents: architectureComponents,
      technologiesTools: technologies,
      performanceEvaluation: normalizeInlineText(performanceEvaluation),
      conclusion: normalizeInlineText(conclusion),
      highlights: highlights,
      isAcademicLike: academicSignals,
    );
  }

  static String buildConceptSummary({
    String? title,
    String? summary,
    List<String> keyPoints = const <String>[],
    String? noteBody,
    String? transcript,
    String? sourceKind,
  }) {
    final profile = buildContentProfile(
      title: title,
      summary: summary,
      keyPoints: keyPoints,
      noteBody: noteBody,
      transcript: transcript,
      sourceKind: sourceKind,
    );
    final lines = <String>[];
    if (profile.topic.isNotEmpty) {
      lines.add('Topic: ${profile.topic}');
    }
    if (profile.problem.isNotEmpty) {
      lines.add('Problem: ${profile.problem}');
    }
    if (profile.goal.isNotEmpty) {
      lines.add('Goal: ${profile.goal}');
    }
    if (profile.proposedApproach.isNotEmpty) {
      lines.add('Approach: ${profile.proposedApproach}');
    }
    if (profile.architectureComponents.isNotEmpty) {
      lines.add(
        'Architecture/components: ${profile.architectureComponents.join(', ')}',
      );
    }
    if (profile.technologiesTools.isNotEmpty) {
      lines.add('Technologies/tools: ${profile.technologiesTools.join(', ')}');
    }
    if (profile.performanceEvaluation.isNotEmpty) {
      lines.add('Results/evaluation: ${profile.performanceEvaluation}');
    }
    if (profile.conclusion.isNotEmpty &&
        !areSemanticallySimilar(
          profile.conclusion,
          profile.performanceEvaluation,
        )) {
      lines.add('Conclusion: ${profile.conclusion}');
    }

    if (lines.length <= 2) {
      final normalizedSummary = normalizeInlineText(summary ?? '');
      if (normalizedSummary.isNotEmpty &&
          !looksLikeMetadataLine(normalizedSummary) &&
          !looksLikeGarbageTitle(normalizedSummary)) {
        lines.add('Summary: $normalizedSummary');
      }
      final cleanPoints = <String>{};
      for (final point in keyPoints) {
        final normalizedPoint = normalizeInlineText(point);
        if (normalizedPoint.isEmpty || looksLikeMetadataLine(normalizedPoint)) {
          continue;
        }
        cleanPoints.add(normalizedPoint);
        if (cleanPoints.length == 3) break;
      }
      for (final point in cleanPoints) {
        lines.add('- $point');
      }
    }

    for (final highlight in profile.highlights) {
      final line = '- $highlight';
      if (lines.any((existing) => areSemanticallySimilar(existing, line))) {
        continue;
      }
      lines.add(line);
      if (lines.length >= 9) break;
    }

    return lines.join('\n').trim();
  }

  static List<String> buildSemanticHighlights(
    String text, {
    String? preferredLeadText,
    int maxItems = 3,
  }) {
    final candidates = <String>[
      if ((preferredLeadText ?? '').trim().isNotEmpty)
        preferredLeadText!.trim(),
      text.trim(),
    ];
    final scored = <_ScoredSentence>[];
    for (int candidateIndex = 0;
        candidateIndex < candidates.length;
        candidateIndex++) {
      final candidate = candidates[candidateIndex];
      if (candidate.isEmpty) continue;
      final sentences = _semanticSentences(candidate);
      for (int index = 0; index < sentences.length; index++) {
        final sentence = normalizeInlineText(sentences[index]);
        if (sentence.isEmpty ||
            looksLikeMetadataLine(sentence) ||
            looksMetadataDriven(sentence) ||
            isGenericStudyPhrase(sentence)) {
          continue;
        }
        var score = 100 - (candidateIndex * 12) - (index * 4);
        final lower = sentence.toLowerCase();
        if (RegExp(
          r'\b(problem|challenge|focus|goal|approach|method|architecture|component|result|evaluation|conclusion)\b',
        ).hasMatch(lower)) {
          score += 18;
        }
        if (extractTechnologyTerms(sentence, maxItems: 2).isNotEmpty) {
          score += 8;
        }
        scored.add(_ScoredSentence(sentence: sentence, score: score));
      }
    }
    scored.sort((a, b) => b.score.compareTo(a.score));

    final highlights = <String>[];
    for (final item in scored) {
      if (highlights.any(
        (existing) => areSemanticallySimilar(existing, item.sentence),
      )) {
        continue;
      }
      highlights.add(_clip(item.sentence, 180));
      if (highlights.length == maxItems) break;
    }
    return highlights;
  }

  static List<String> extractTechnologyTerms(
    String text, {
    int maxItems = 6,
  }) {
    final results = <String>[];
    final seen = <String>{};

    void add(String rawValue) {
      final cleaned = normalizeInlineText(
        rawValue.replaceAll(RegExp(r'^[^\w#+.-]+|[^\w#+.-]+$'), ''),
      );
      if (cleaned.isEmpty) return;
      final lower = cleaned.toLowerCase();
      if (_semanticStopWords.contains(lower) ||
          _technologyFalsePositives.contains(lower) ||
          looksLikeMetadataLine(cleaned) ||
          lower == 'abstract' ||
          lower == 'introduction' ||
          lower == 'conclusion') {
        return;
      }
      if (!seen.add(lower)) return;
      results.add(cleaned);
    }

    final lowerText = text.toLowerCase();
    for (final item in _technologyLexicon) {
      if (RegExp('\\b${RegExp.escape(item)}\\b').hasMatch(lowerText)) {
        add(_smartTitleCase(item));
        if (results.length == maxItems) return results;
      }
    }

    for (final match in RegExp(
      r'\b(?:[A-Z]{2,}|[A-Z][A-Za-z0-9.+#-]{1,}(?:\s+[A-Z][A-Za-z0-9.+#-]{1,})?)\b',
    ).allMatches(text)) {
      add(match.group(0) ?? '');
      if (results.length == maxItems) return results;
    }

    return results;
  }

  static String openingExcerpt(String text, {int maxChars = 320}) {
    final normalized = normalizeInlineText(text);
    return _clip(normalized, maxChars);
  }

  static String? _meaningfulTitle(String? text) {
    final normalized = normalizeInlineText(text ?? '');
    if (normalized.isEmpty || looksLikeGarbageTitle(normalized)) {
      return null;
    }
    return _stripOuterPunctuation(normalized);
  }

  static String? _deriveTitleFromText(String text) {
    for (final sentence in _semanticSentences(text)) {
      var candidate = normalizeInlineText(sentence);
      if (candidate.isEmpty) continue;
      candidate = candidate.replaceFirst(
        RegExp(
          r'^(this (paper|study|article|document)\s+(presents|proposes|describes|examines|explores|introduces|focuses on)\s+)',
          caseSensitive: false,
        ),
        '',
      );
      candidate = candidate.replaceFirst(
        RegExp(
          r'^(the (paper|study|article)\s+(shows|describes|examines|explores)\s+)',
          caseSensitive: false,
        ),
        '',
      );
      candidate = candidate.replaceFirst(
        RegExp(
          r'^(we\s+(present|propose|describe|examine|explore|introduce)\s+)',
          caseSensitive: false,
        ),
        '',
      );
      candidate = candidate.replaceAll(RegExp(r'[.;:,]+$'), '');
      final words = candidate
          .split(RegExp(r'\s+'))
          .where((word) => word.trim().isNotEmpty)
          .take(10)
          .toList(growable: false);
      if (words.isEmpty) continue;
      final clipped = _smartTitleCase(words.join(' '));
      if (!looksLikeGarbageTitle(clipped)) {
        return clipped;
      }
    }
    return null;
  }

  static List<String> _semanticSentences(String text) {
    final normalized = normalizeMultilineText(text);
    if (normalized.isEmpty) return const <String>[];
    return normalized
        .split(RegExp(r'(?<=[.!?])\s+|\n+'))
        .map(normalizeInlineText)
        .where(
          (sentence) =>
              sentence.isNotEmpty &&
              sentence.length >= 24 &&
              !looksLikeMetadataLine(sentence),
        )
        .toList(growable: false);
  }

  static Map<String, List<String>> _extractAcademicSections(String text) {
    final sections = <String, List<String>>{};
    var current = 'opening';
    for (final rawLine in normalizeMultilineText(text).split('\n')) {
      final line = normalizeInlineText(rawLine);
      if (line.isEmpty) continue;
      final section = _matchAcademicSectionHeader(line);
      if (section != null) {
        current = section;
        sections.putIfAbsent(current, () => <String>[]);
        continue;
      }
      if (current == 'references' || current == 'keywords') continue;
      if (looksLikeMetadataLine(line)) continue;
      sections.putIfAbsent(current, () => <String>[]).add(line);
    }
    return sections;
  }

  static String? _matchAcademicSectionHeader(String line) {
    final normalized = normalizeInlineText(line)
        .toLowerCase()
        .replaceFirst(RegExp(r'^\d+(\.\d+)*\s+'), '');
    if (normalized.isEmpty) return null;
    if (RegExp(r'^(abstract|summary|ozet|oz)\b').hasMatch(normalized)) {
      return 'abstract';
    }
    if (RegExp(
      r'^(introduction|background|giris|overview)\b',
    ).hasMatch(normalized)) {
      return 'introduction';
    }
    if (RegExp(
      r'^(problem statement|motivation|research problem)\b',
    ).hasMatch(normalized)) {
      return 'problem';
    }
    if (RegExp(
      r'^(approach|method|methodology|proposed approach|model|framework)\b',
    ).hasMatch(normalized)) {
      return 'approach';
    }
    if (RegExp(
      r'^(architecture|system design|system architecture|components?|pipeline)\b',
    ).hasMatch(normalized)) {
      return 'architecture';
    }
    if (RegExp(
      r'^(implementation|technologies|technology|tools|toolchain|stack)\b',
    ).hasMatch(normalized)) {
      return 'technology';
    }
    if (RegExp(
      r'^(results?|evaluation|experiments?|performance|findings|analysis)\b',
    ).hasMatch(normalized)) {
      return 'evaluation';
    }
    if (RegExp(
      r'^(discussion|conclusion|future work|limitations)\b',
    ).hasMatch(normalized)) {
      return 'conclusion';
    }
    if (RegExp(
      r'^(keywords?|index terms|anahtar kelimeler)\b',
    ).hasMatch(normalized)) {
      return 'keywords';
    }
    if (RegExp(
      r'^(references|bibliography|acknowledg|appendix)\b',
    ).hasMatch(normalized)) {
      return 'references';
    }
    return null;
  }

  static String _sectionText(
    Map<String, List<String>> sections,
    List<String> keys,
  ) {
    final output = <String>[];
    for (final key in keys) {
      output.addAll(sections[key] ?? const <String>[]);
    }
    return output.join(' ').trim();
  }

  static String _firstMatchingSentence(
    List<String> texts,
    List<Pattern> patterns, {
    String? fallback,
  }) {
    for (final text in texts) {
      for (final sentence in _semanticSentences(text)) {
        final lower = sentence.toLowerCase();
        final matches = patterns.any((pattern) {
          if (pattern is String) return lower.contains(pattern);
          if (pattern is RegExp) return pattern.hasMatch(lower);
          return false;
        });
        if (matches) {
          return sentence;
        }
      }
    }
    return fallback?.trim() ?? '';
  }

  static String _firstMeaningfulSentence(String text) {
    final sentences = _semanticSentences(text);
    return sentences.isEmpty ? '' : sentences.first;
  }

  static String _lastMeaningfulSentence(String text) {
    final sentences = _semanticSentences(text);
    return sentences.isEmpty ? '' : sentences.last;
  }

  static List<String> _extractArchitectureComponents({
    required String architectureSentence,
    required String combinedText,
    required List<String> technologies,
  }) {
    final output = <String>[];
    final seen = <String>{};

    void add(String value) {
      final cleaned = normalizeInlineText(
        value.replaceAll(RegExp(r'^[^\w#+.-]+|[^\w#+.-]+$'), ''),
      );
      if (cleaned.isEmpty ||
          _technologyFalsePositives.contains(cleaned.toLowerCase()) ||
          looksLikeMetadataLine(cleaned) ||
          !seen.add(cleaned.toLowerCase())) {
        return;
      }
      output.add(cleaned);
    }

    final base = architectureSentence.trim().isNotEmpty
        ? architectureSentence
        : combinedText;
    for (final item in technologies) {
      add(item);
    }
    for (final chunk in base.split(RegExp(r',| and | ile | ve '))) {
      final cleaned = normalizeInlineText(chunk);
      if (cleaned.length < 3) continue;
      if (cleaned.split(' ').length <= 6 &&
          !isGenericStudyPhrase(cleaned) &&
          !looksLikeMetadataLine(cleaned)) {
        final words = cleaned.split(' ');
        final candidate = words.length > 5
            ? words.sublist(words.length - 5).join(' ')
            : cleaned;
        add(candidate);
      }
      if (output.length >= 5) break;
    }
    return output.take(5).toList(growable: false);
  }

  static List<String> _semanticTokens(String text) {
    final tokens = <String>[];
    final seen = <String>{};
    for (final raw in normalizeInlineText(text)
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))) {
      final normalized = _normalizeSemanticToken(raw);
      if (normalized.isEmpty ||
          _semanticStopWords.contains(normalized) ||
          !seen.add(normalized)) {
        continue;
      }
      tokens.add(normalized);
    }
    return tokens;
  }

  static String _normalizeSemanticToken(String token) {
    if (token.isEmpty) return '';
    var normalized = token.trim();
    if (normalized.length <= 2) return '';
    if (normalized.endsWith('ing') && normalized.length > 5) {
      normalized = normalized.substring(0, normalized.length - 3);
    } else if (normalized.endsWith('ed') && normalized.length > 4) {
      normalized = normalized.substring(0, normalized.length - 2);
    } else if (normalized.endsWith('es') && normalized.length > 4) {
      normalized = normalized.substring(0, normalized.length - 2);
    } else if (normalized.endsWith('s') && normalized.length > 4) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }

  static bool _isSectionLabel(String value) {
    return RegExp(
      r'^(abstract|summary|introduction|conclusion|references|bibliography|keywords?|index terms|anahtar kelimeler|ozet|oz)\b',
      caseSensitive: false,
    ).hasMatch(value);
  }

  static String _smartTitleCase(String value) {
    return value.split(' ').map((word) {
      final trimmed = word.trim();
      if (trimmed.isEmpty) return trimmed;
      if (trimmed.toUpperCase() == trimmed && trimmed.length <= 6) {
        return trimmed;
      }
      final lower = trimmed.toLowerCase();
      return '${lower[0].toUpperCase()}${lower.substring(1)}';
    }).join(' ');
  }

  static String _stripOuterPunctuation(String value) {
    return value.replaceAll(RegExp(r'''^["'`(]+|["'`),.:;]+$'''), '').trim();
  }

  static bool _hasEnoughSignal(String value) => _signalCharCount(value) >= 4;

  static int _signalCharCount(String value) {
    var count = 0;
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      if (RegExp(r'[A-Za-z]').hasMatch(char) ||
          (rune > 127 && !_isUnicodePunctuationOrSpace(char))) {
        count++;
      }
    }
    return count;
  }

  static bool _isUnicodePunctuationOrSpace(String value) {
    return RegExp(
      r'''^[\s\d!"#$%&'()*+,\-./:;<=>?@\[\]^_`{|}~]+$''',
    ).hasMatch(value);
  }

  static String _clip(String text, int maxChars) {
    if (text.length <= maxChars) return text;
    return '${text.substring(0, maxChars - 3).trimRight()}...';
  }
}

class _ScoredSentence {
  const _ScoredSentence({
    required this.sentence,
    required this.score,
  });

  final String sentence;
  final int score;
}
