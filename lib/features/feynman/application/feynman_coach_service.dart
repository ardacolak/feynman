import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/feynman/domain/feynman_models.dart';

abstract class FeynmanCoachService {
  List<FeynmanTopic> suggestedTopics();

  FeynmanTopic buildTopic(
    String rawTopic, {
    bool sourcedFromNotes = false,
  });

  Future<FeynmanAnalysis> analyzeFirstExplanation({
    required FeynmanTopic topic,
    required String explanation,
  });

  Future<FeynmanSessionRecord> finalizeSession({
    required FeynmanTopic topic,
    required String firstExplanation,
    required String rewrittenExplanation,
    required FeynmanAnalysis initialAnalysis,
  });

  String rewriteHintForGap(FeynmanGap gap);

  static const String llmSystemPrompt =
      'Sen destekleyici bir öğrenme koçusun. Kullanıcının yazdığı açıklamayı '
      'değerlendir. Asla sert veya yargılayıcı olma. Amaç kullanıcıyı '
      'utandırmak değil, daha sade ve daha anlaşılır anlatmasını sağlamak. '
      'Karmaşık yerleri işaretle, eksik açıklanan kavramları bul, gereksiz '
      'teknik dili azaltmasını öner, örnek eklenmesi gereken noktaları belirt. '
      'Geri bildirimlerin kısa, net, motive edici ve uygulanabilir olsun.';
}

class DummyFeynmanCoachService implements FeynmanCoachService {
  DummyFeynmanCoachService._();

  static final DummyFeynmanCoachService instance = DummyFeynmanCoachService._();

  static const List<String> _technicalTerms = <String>[
    'algoritma',
    'algoritmik',
    'senkronizasyon',
    'mitokondri',
    'fotosentez',
    'enzim',
    'nöron',
    'kuantum',
    'soyutlama',
    'regresyon',
    'vektör',
    'parametre',
    'hipotez',
    'protokol',
    'konfigürasyon',
    'architecture',
    'framework',
    'abstraction',
    'polymorphism',
    'inheritance',
    'gradient',
    'activation',
  ];

  static const List<_TopicSeed> _seeds = <_TopicSeed>[
    _TopicSeed(
      title: 'Fotosentez nasıl çalışır?',
      description:
          'Güneş ışığının bitkiler için nasıl enerjiye dönüştüğünü basit dille açıkla.',
      difficulty: FeynmanTopicDifficulty.starter,
      estimatedDuration: Duration(minutes: 9),
    ),
    _TopicSeed(
      title: 'Yapay sinir ağları ne yapar?',
      description:
          'Bir modelin örneklerden öğrenmesini, günlük hayattan bir benzetmeyle anlat.',
      difficulty: FeynmanTopicDifficulty.building,
      estimatedDuration: Duration(minutes: 12),
    ),
    _TopicSeed(
      title: 'Enflasyon neden yükselir?',
      description:
          'Fiyatların neden arttığını neden-sonuç ilişkisiyle ve kısa örneklerle sadeleştir.',
      difficulty: FeynmanTopicDifficulty.building,
      estimatedDuration: Duration(minutes: 11),
    ),
  ];

  @override
  List<FeynmanTopic> suggestedTopics() {
    return _seeds
        .map(
          (seed) => FeynmanTopic(
            id: _topicId(seed.title),
            title: seed.title,
            description: seed.description,
            difficulty: seed.difficulty,
            estimatedDuration: seed.estimatedDuration,
          ),
        )
        .toList(growable: false);
  }

  @override
  FeynmanTopic buildTopic(
    String rawTopic, {
    bool sourcedFromNotes = false,
  }) {
    final normalized = rawTopic.trim();
    final title = _normalizeTitle(normalized);
    final difficulty = _difficultyForTopic(title);
    final estimatedDuration = switch (difficulty) {
      FeynmanTopicDifficulty.starter => const Duration(minutes: 8),
      FeynmanTopicDifficulty.building => const Duration(minutes: 11),
      FeynmanTopicDifficulty.stretch => const Duration(minutes: 15),
    };
    return FeynmanTopic(
      id: _topicId(title),
      title: title,
      sourcedFromNotes: sourcedFromNotes,
      description:
          _descriptionForTopic(title, sourcedFromNotes: sourcedFromNotes),
      difficulty: difficulty,
      estimatedDuration: estimatedDuration,
    );
  }

  @override
  Future<FeynmanAnalysis> analyzeFirstExplanation({
    required FeynmanTopic topic,
    required String explanation,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return _analyze(topic: topic, explanation: explanation);
  }

  @override
  Future<FeynmanSessionRecord> finalizeSession({
    required FeynmanTopic topic,
    required String firstExplanation,
    required String rewrittenExplanation,
    required FeynmanAnalysis initialAnalysis,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 760));
    final finalAnalysis =
        _analyze(topic: topic, explanation: rewrittenExplanation);
    final now = DateTime.now();
    final strengths = <String>[
      if (finalAnalysis.simplicityScore >= initialAnalysis.simplicityScore)
        'İkinci versiyon daha sade ve okunması daha kolay.',
      if (finalAnalysis.hasExample) 'Anlatım somut örneklerle desteklenmiş.',
      if (finalAnalysis.hasCauseEffect)
        'Neden-sonuç akışı artık daha net görünüyor.',
      if (finalAnalysis.hardSentenceCount == 0)
        'Uzun ve yorucu cümleler temizlenmiş.',
      if (finalAnalysis.technicalTermCount <= 2)
        'Teknik dil daha kontrollü kullanılmış.',
    ];

    final finalImprovementAreas = finalAnalysis.detectedGaps.isEmpty
        ? const <String>[
            'Yarın kısa bir tekrar yaparsan konu daha kalıcı hale gelir.',
          ]
        : finalAnalysis.detectedGaps
            .take(2)
            .map((gap) => gap.detail)
            .toList(growable: false);

    final achievements = <FeynmanAchievement>[
      const FeynmanAchievement(
        id: 'first_feynman',
        title: 'İlk Feynman tamamlandı',
        detail: 'Bir konuyu kendi cümlelerinle sadeleştirerek bitirdin.',
        icon: Icons.workspace_premium_rounded,
      ),
      if (finalAnalysis.simplicityScore >= 84)
        const FeynmanAchievement(
          id: 'very_clear',
          title: 'Çok sade anlattın',
          detail: 'Açıklaman yeni başlayan biri için daha rahat takip edilir.',
          icon: Icons.auto_awesome_rounded,
        ),
    ];

    final streakDays = 3 + (finalAnalysis.simplicityScore >= 80 ? 1 : 0);
    final weeklyGoalProgress =
        math.min(4, 2 + (finalAnalysis.clarityScore >= 78 ? 1 : 0));

    return FeynmanSessionRecord(
      topicId: topic.id,
      topicTitle: topic.title,
      userFirstExplanation: firstExplanation.trim(),
      detectedGaps: initialAnalysis.detectedGaps,
      clarityScore: finalAnalysis.clarityScore,
      simplicityScore: finalAnalysis.simplicityScore,
      technicalTermCount: finalAnalysis.technicalTermCount,
      rewrittenExplanation: rewrittenExplanation.trim(),
      finalSummary: _buildFinalSummary(
        topic: topic,
        rewrittenExplanation: rewrittenExplanation,
      ),
      completedAt: now,
      streakImpact: 1,
      reviewDueDate: now.add(const Duration(days: 2)),
      strengths: strengths.take(3).toList(growable: false),
      finalImprovementAreas: finalImprovementAreas,
      gamification: FeynmanGamificationSnapshot(
        streakDays: streakDays,
        weeklyGoalProgress: weeklyGoalProgress,
        weeklyGoalTarget: 4,
        achievements: achievements,
        reviewSuggestion:
            'Bu konuyu ${_formatReviewDate(now.add(const Duration(days: 2)))} tarihinde bir kez daha kısa cümlelerle tekrar et.',
      ),
    );
  }

  @override
  String rewriteHintForGap(FeynmanGap gap) => gap.rewriteHint;

  FeynmanAnalysis _analyze({
    required FeynmanTopic topic,
    required String explanation,
  }) {
    final normalized = explanation.trim();
    final lower = normalized.toLowerCase();
    final sentences = _sentences(normalized);
    final words = _words(normalized);
    final technicalTerms = _countTechnicalTerms(lower);
    final hardSentenceCount =
        sentences.where((sentence) => _words(sentence).length >= 19).length;
    final hasExample =
        RegExp(r'\b(örne|örnek|mesela|örneğin|for example|like)\b')
            .hasMatch(lower);
    final hasCauseEffect = RegExp(
            r'\b(çünkü|bu yüzden|bu nedenle|neden|sonuç|because|so|therefore)\b')
        .hasMatch(lower);
    final hasSimpleOpening =
        RegExp(r'\b(yani|kısaca|aslında|temelde)\b').hasMatch(lower);
    final avgSentenceLength = sentences.isEmpty
        ? words.length.toDouble()
        : words.length / sentences.length;

    final gaps = <FeynmanGap>[
      if (!hasCauseEffect)
        const FeynmanGap(
          id: 'cause_effect',
          title: 'Neden-sonuç ilişkisi eksik',
          detail:
              'Bu konunun neden böyle çalıştığını bir cümleyle bağlamak anlatımı güçlendirir.',
          actionLabel: 'Bu kavramı açıkla',
          rewriteHint: 'Bir cümlede neden-sonuç ilişkisini netleştir.',
        ),
      if (!hasExample)
        const FeynmanGap(
          id: 'example_missing',
          title: 'Örnek verilmemiş',
          detail:
              'Günlük hayattan küçük bir örnek konuyu daha hızlı anlaşılır yapar.',
          actionLabel: 'Örnek ekle',
          rewriteHint: 'Kısa ve somut bir örnek ekle.',
        ),
      if (technicalTerms >= 3)
        const FeynmanGap(
          id: 'technical_terms',
          title: 'Bazı terimler açıklanmamış',
          detail:
              'Teknik kelimeler var ama bunların ne anlama geldiği sadeleştirilmemiş.',
          actionLabel: 'Daha basit yaz',
          rewriteHint: 'Teknik terimleri günlük dilde yeniden ifade et.',
        ),
      if (hardSentenceCount > 0)
        const FeynmanGap(
          id: 'long_sentences',
          title: 'Bazı cümleler fazla uzun',
          detail:
              'Uzun cümleler, hiç bilmeyen biri için akışı zorlaştırabilir.',
          actionLabel: 'Daha basit yaz',
          rewriteHint: 'Uzun cümleleri iki kısa cümleye böl.',
        ),
      if (words.length < 26)
        const FeynmanGap(
          id: 'too_short',
          title: 'Ana fikir biraz kısa kalmış',
          detail:
              'Konunun ne yaptığı ve neden önemli olduğu biraz daha açılabilir.',
          actionLabel: 'Bu kavramı açıkla',
          rewriteHint:
              'Konunun ne yaptığını ve neden önemli olduğunu bir cümle daha ekle.',
        ),
    ];

    final simplicityBase = 92 -
        (technicalTerms * 7) -
        (hardSentenceCount * 11) -
        ((avgSentenceLength - 12).clamp(0, 12).round() * 2) +
        (hasExample ? 6 : 0) +
        (hasSimpleOpening ? 4 : 0);
    final clarityBase = 66 +
        (hasCauseEffect ? 12 : 0) +
        (hasExample ? 8 : 0) +
        (sentences.length >= 3 ? 6 : 0) -
        (hardSentenceCount * 5) -
        (words.length < 18 ? 8 : 0);

    final simplicityScore = simplicityBase.clamp(24, 98);
    final clarityScore = clarityBase.clamp(28, 97);

    final wins = <String>[
      if (words.isNotEmpty) 'Harika başlangıç.',
      if (hasCauseEffect) 'Akışta neden-sonuç bağı kurulmuş.',
      if (hasExample) 'Örnek kullanman anlatımı güçlendirmiş.',
      if (technicalTerms <= 2) 'Dil oldukça sade tutulmuş.',
      if (hardSentenceCount == 0 && sentences.isNotEmpty)
        'Cümleler kısa ve nefes aldırıyor.',
    ];

    final coachMessage = _coachMessage(
      topic: topic,
      simplicityScore: simplicityScore,
      clarityScore: clarityScore,
      gapCount: gaps.length,
    );

    return FeynmanAnalysis(
      simplicityScore: simplicityScore,
      clarityScore: clarityScore,
      technicalTermCount: technicalTerms,
      hardSentenceCount: hardSentenceCount,
      missingPointCount: gaps.length,
      hasTechnicalWarning: technicalTerms >= 3,
      hasHardSentenceWarning: hardSentenceCount > 0,
      hasExample: hasExample,
      hasCauseEffect: hasCauseEffect,
      coachMessage: coachMessage,
      wins: wins.take(3).toList(growable: false),
      detectedGaps: gaps.take(4).toList(growable: false),
    );
  }

  String _buildFinalSummary({
    required FeynmanTopic topic,
    required String rewrittenExplanation,
  }) {
    final sentences = _sentences(rewrittenExplanation.trim());
    final base = sentences.take(2).join(' ');
    if (base.isEmpty) {
      return '${topic.title} artık daha sade bir akışla açıklanıyor.';
    }
    return base.length > 220 ? '${base.substring(0, 217)}...' : base;
  }

  int _countTechnicalTerms(String lowerText) {
    int count = 0;
    for (final term in _technicalTerms) {
      if (RegExp('\\b${RegExp.escape(term)}\\b').hasMatch(lowerText)) {
        count++;
      }
    }
    return count;
  }

  List<String> _sentences(String text) {
    return text
        .split(RegExp(r'[.!?\n]+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  List<String> _words(String text) {
    return text
        .split(RegExp(r'\s+'))
        .map((word) => word.replaceAll(
            RegExp(r'^[^\wçğıöşüÇĞİÖŞÜ]+|[^\wçğıöşüÇĞİÖŞÜ]+$'), ''))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
  }

  String _coachMessage({
    required FeynmanTopic topic,
    required int simplicityScore,
    required int clarityScore,
    required int gapCount,
  }) {
    if (simplicityScore >= 82 && clarityScore >= 80 && gapCount <= 1) {
      return 'Güzel ilerliyorsun. ${topic.title} konusu artık yeni başlayan biri için daha anlaşılır görünüyor.';
    }
    if (gapCount >= 3) {
      return 'Harika başlangıç. Bunu biraz daha basitleştirebiliriz; birkaç küçük dokunuş anlatımı ciddi şekilde netleştirecek.';
    }
    if (simplicityScore < 60) {
      return 'Sanki bilen birine anlatmışsın; şimdi hiç bilmeyen biri için birkaç terimi daha sadeleştirelim.';
    }
    return 'Bu kısım anlaşılır ama örnek eklenirse daha güçlü olur. Bir kez daha yazarsan çok daha net olacak.';
  }

  FeynmanTopicDifficulty _difficultyForTopic(String title) {
    final lower = title.toLowerCase();
    if (RegExp(r'\b(kuantum|nöral|sinir|algoritma|mikroekonomi|mitokondri)\b')
        .hasMatch(lower)) {
      return FeynmanTopicDifficulty.stretch;
    }
    if (title.split(RegExp(r'\s+')).length >= 4) {
      return FeynmanTopicDifficulty.building;
    }
    return FeynmanTopicDifficulty.starter;
  }

  String _descriptionForTopic(String title, {required bool sourcedFromNotes}) {
    final prefix =
        sourcedFromNotes ? 'Notlarından çıkan bu konuyu' : 'Bu konuyu';
    return '$prefix kısa cümlelerle, neden-sonuç ilişkisi ve bir örnek kullanarak sadeleştir.';
  }

  String _normalizeTitle(String rawTopic) {
    if (rawTopic.isEmpty) return 'Yeni konu';
    final trimmed = rawTopic.trim();
    if (trimmed.length == 1) return trimmed.toUpperCase();
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }

  static String _topicId(String title) {
    return title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9çğıöşü]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  String _formatReviewDate(DateTime date) {
    const months = <String>[
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}

class _TopicSeed {
  final String title;
  final String description;
  final FeynmanTopicDifficulty difficulty;
  final Duration estimatedDuration;

  const _TopicSeed({
    required this.title,
    required this.description,
    required this.difficulty,
    required this.estimatedDuration,
  });
}
