import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/feynman/domain/feynman_models.dart';

class FeynmanSurfaceCard extends StatelessWidget {
  const FeynmanSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = Colors.white,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 22,
            spreadRadius: -10,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class FeynmanSectionHeader extends StatelessWidget {
  const FeynmanSectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      color: const Color(0xFFF8F6FE),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE8DEFF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFF8065EF),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  key: const Key('feynmanSectionTitle'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF181922),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: Color(0xFF5C6070),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FeynmanProgressTracker extends StatelessWidget {
  const FeynmanProgressTracker({
    super.key,
    required this.activeStep,
  });

  final int activeStep;

  static const List<String> _labels = <String>[
    'Konuyu seç',
    'Açıkla',
    'Eksikleri gör',
    'Yeniden yaz',
    'Özetle',
  ];

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      color: const Color(0xFFF6F5FB),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Feynman akışı',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF23252F),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(_labels.length, (index) {
              final active = index <= activeStep;
              final current = index == activeStep;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                      right: index == _labels.length - 1 ? 0 : 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: 9,
                        decoration: BoxDecoration(
                          color: active
                              ? (current
                                  ? const Color(0xFF8A70F3)
                                  : const Color(0xFFC7B9FF))
                              : const Color(0xFFE3E2EA),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _labels[index],
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.25,
                          fontWeight:
                              current ? FontWeight.w800 : FontWeight.w700,
                          color: active
                              ? const Color(0xFF31333B)
                              : const Color(0xFF979BA8),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class FeynmanTopicCard extends StatelessWidget {
  const FeynmanTopicCard({
    super.key,
    required this.topic,
    this.onPrimaryTap,
    this.primaryLabel = 'Başla',
    this.emphasisLabel,
  });

  final FeynmanTopic topic;
  final VoidCallback? onPrimaryTap;
  final String primaryLabel;
  final String? emphasisLabel;

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      key: const Key('feynmanTopicCard'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  topic.title,
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF181922),
                  ),
                ),
              ),
              if (emphasisLabel != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5EEFF),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    emphasisLabel!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF7C60EE),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            topic.description,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Color(0xFF5B5F6D),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _InfoChip(
                icon: Icons.signal_cellular_alt_rounded,
                label: topic.difficulty.label,
                color: topic.difficulty.color,
              ),
              _InfoChip(
                icon: Icons.schedule_rounded,
                label: topic.estimatedDurationLabel,
                color: const Color(0xFF7E8AA6),
              ),
              if (topic.sourcedFromNotes)
                const _InfoChip(
                  icon: Icons.menu_book_rounded,
                  label: 'Notlarından',
                  color: Color(0xFF4FA7A6),
                ),
            ],
          ),
          if (onPrimaryTap != null) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('feynmanStartButton'),
                onPressed: onPrimaryTap,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFF8A70F3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  primaryLabel,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class FeynmanSuggestionCard extends StatelessWidget {
  const FeynmanSuggestionCard({
    super.key,
    required this.topic,
    required this.onTap,
  });

  final FeynmanTopic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE8E6F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              topic.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1B1C24),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              topic.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.8,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: Color(0xFF666B79),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${topic.difficulty.label} • ${topic.estimatedDurationLabel}',
                    style: TextStyle(
                      fontSize: 11.8,
                      fontWeight: FontWeight.w700,
                      color: topic.difficulty.color,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFF8A70F3),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FeynmanEmptyStateCard extends StatelessWidget {
  const FeynmanEmptyStateCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeynmanSurfaceCard(
      color: Color(0xFFF8F8FB),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Önce bir konu seç',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1B22),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Alttaki giriş alanından kendi konunu yazabilir ya da hazır kartlardan birini seçebilirsin. Sonra konuyu sanki 10 yaşındaki birine anlatıyormuş gibi sadeleştireceğiz.',
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Color(0xFF606574),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class FeynmanWritingPanel extends StatelessWidget {
  const FeynmanWritingPanel({
    super.key,
    required this.title,
    required this.description,
    required this.controller,
    required this.focusNode,
    required this.buttonLabel,
    required this.onSubmit,
    this.fieldEnabled = true,
    this.submitEnabled = true,
    this.fieldKey,
    this.buttonKey,
    this.activeHints = const <String>[],
  });

  final String title;
  final String description;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String buttonLabel;
  final VoidCallback onSubmit;
  final bool fieldEnabled;
  final bool submitEnabled;
  final Key? fieldKey;
  final Key? buttonKey;
  final List<String> activeHints;

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17181F),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Color(0xFF5D6270),
              fontWeight: FontWeight.w600,
            ),
          ),
          if (activeHints.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: activeHints
                  .map(
                    (hint) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5EEFF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        hint,
                        style: const TextStyle(
                          fontSize: 12.2,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF7E65EA),
                        ),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7FA),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE7E6EF)),
            ),
            child: TextField(
              key: fieldKey,
              controller: controller,
              focusNode: focusNode,
              enabled: fieldEnabled,
              maxLines: 9,
              minLines: 9,
              textInputAction: TextInputAction.newline,
              decoration: const InputDecoration(
                hintText:
                    'Bu konuyu çok basit şekilde anlat...\n\nSanki hiç bilmeyen birine açıklıyormuş gibi yaz...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.fromLTRB(16, 16, 16, 16),
                hintStyle: TextStyle(
                  color: Color(0xFF9DA2AE),
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HelperPill(label: 'Kısa cümle kur'),
              _HelperPill(label: 'Teknik terimleri azalt'),
              _HelperPill(label: 'Örnek ver'),
              _HelperPill(label: 'Karmaşık anlatma'),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: buttonKey,
              onPressed: submitEnabled ? onSubmit : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1C1D24),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFB9BCC7),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 0,
              ),
              child: Text(
                buttonLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FeynmanAnalyzingCard extends StatelessWidget {
  const FeynmanAnalyzingCard({
    super.key,
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      color: const Color(0xFFFBF8FF),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEFE7FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: Color(0xFF8A70F3),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF171821),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 13.8,
                    height: 1.42,
                    color: Color(0xFF636876),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FeynmanAnalysisCard extends StatelessWidget {
  const FeynmanAnalysisCard({
    super.key,
    required this.analysis,
  });

  final FeynmanAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      key: const Key('feynmanAnalysisCard'),
      color: const Color(0xFFFDFBFF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Anlatım değerlendirmesi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17181F),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            analysis.coachMessage,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Color(0xFF5E6372),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ScoreTile(
                  label: 'Sadelik puanı',
                  score: analysis.simplicityScore,
                  color: const Color(0xFF7C66EE),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ScoreTile(
                  label: 'Açıklık puanı',
                  score: analysis.clarityScore,
                  color: const Color(0xFF57A7A1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricMiniCard(
                  label: 'Eksik nokta',
                  value: '${analysis.missingPointCount}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricMiniCard(
                  label: 'Teknik ifade',
                  value: '${analysis.technicalTermCount}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricMiniCard(
                  label: 'Uzun cümle',
                  value: '${analysis.hardSentenceCount}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (analysis.hasTechnicalWarning)
                const _WarningPill(label: 'Fazla teknik ifade uyarısı'),
              if (analysis.hasHardSentenceWarning)
                const _WarningPill(label: 'Anlaşılması zor cümle uyarısı'),
              if (!analysis.hasTechnicalWarning &&
                  !analysis.hasHardSentenceWarning)
                const _PositivePill(
                  label: 'Dil destekleyici ve dengeli görünüyor',
                ),
            ],
          ),
          if (analysis.wins.isNotEmpty) ...[
            const SizedBox(height: 16),
            ...analysis.wins.map(
              (win) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: Color(0xFF6CB07B),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        win,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.4,
                          color: Color(0xFF444954),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class FeynmanGapSection extends StatelessWidget {
  const FeynmanGapSection({
    super.key,
    required this.gaps,
    required this.onGapTap,
    required this.onRewriteTap,
  });

  final List<FeynmanGap> gaps;
  final ValueChanged<FeynmanGap> onGapTap;
  final VoidCallback onRewriteTap;

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bilgi boşlukları',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17181F),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bunlar hata değil. Sistem, anlatımı daha anlaşılır yapabilecek yerleri işaretliyor.',
            style: TextStyle(
              fontSize: 13.8,
              height: 1.42,
              color: Color(0xFF666C79),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ...gaps.map(
            (gap) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8FB),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEBEAF2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gap.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1D1E27),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      gap.detail,
                      style: const TextStyle(
                        fontSize: 13.6,
                        height: 1.38,
                        color: Color(0xFF676C79),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        onPressed: () => onGapTap(gap),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF7F67EB),
                          side: const BorderSide(color: Color(0xFFDDD4FF)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                        child: Text(
                          gap.actionLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const Key('feynmanRewriteStartButton'),
              onPressed: onRewriteTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8A70F3),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text(
                'Yeniden yazmaya geç',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FeynmanComparisonCard extends StatelessWidget {
  const FeynmanComparisonCard({
    super.key,
    required this.firstExplanation,
    required this.rewrittenExplanation,
  });

  final String firstExplanation;
  final String rewrittenExplanation;

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      color: const Color(0xFFF7F7FA),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Versiyon farkı',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17181F),
            ),
          ),
          const SizedBox(height: 14),
          _CompareTextBlock(
            label: 'İlk versiyon',
            color: const Color(0xFFE6E6EE),
            text: firstExplanation,
          ),
          const SizedBox(height: 12),
          _CompareTextBlock(
            label: 'Daha net versiyon',
            color: const Color(0xFFE9E0FF),
            text: rewrittenExplanation,
          ),
        ],
      ),
    );
  }
}

class FeynmanFinalSummaryCard extends StatelessWidget {
  const FeynmanFinalSummaryCard({
    super.key,
    required this.session,
  });

  final FeynmanSessionRecord session;

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      key: const Key('feynmanFinalSummaryCard'),
      color: const Color(0xFFFDFBFF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E1FF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFF7E65EA),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Artık bunu daha net anlatabiliyorsun',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17181F),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            session.finalSummary,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.48,
              color: Color(0xFF555C68),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          _LabeledBulletBlock(
            title: 'Güçlü yönler',
            items: session.strengths,
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF6EB47C),
          ),
          const SizedBox(height: 16),
          _LabeledBulletBlock(
            title: 'Geliştirilmesi gereken son alanlar',
            items: session.finalImprovementAreas,
            icon: Icons.lightbulb_rounded,
            color: const Color(0xFFEF9B6C),
          ),
        ],
      ),
    );
  }
}

class FeynmanGamificationCard extends StatelessWidget {
  const FeynmanGamificationCard({
    super.key,
    required this.snapshot,
    required this.reviewDueDate,
  });

  final FeynmanGamificationSnapshot snapshot;
  final DateTime reviewDueDate;

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Öğrenme ritmi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF181922),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricMiniCard(
                  label: 'Streak',
                  value: '${snapshot.streakDays} gün',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricMiniCard(
                  label: 'Haftalık hedef',
                  value:
                      '${snapshot.weeklyGoalProgress}/${snapshot.weeklyGoalTarget}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricMiniCard(
                  label: 'Tekrar günü',
                  value: '${reviewDueDate.day}.${reviewDueDate.month}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: snapshot.weeklyGoalRatio,
              backgroundColor: const Color(0xFFE8E7EF),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF8A70F3)),
            ),
          ),
          const SizedBox(height: 16),
          if (snapshot.achievements.isNotEmpty)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: snapshot.achievements
                  .map(
                    (achievement) => Container(
                      constraints: const BoxConstraints(minWidth: 150),
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F6FE),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            achievement.icon,
                            color: const Color(0xFF7F67EB),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  achievement.title,
                                  style: const TextStyle(
                                    fontSize: 12.6,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF262733),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  achievement.detail,
                                  style: const TextStyle(
                                    fontSize: 11.8,
                                    height: 1.32,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF676C79),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          if (snapshot.achievements.isNotEmpty) const SizedBox(height: 16),
          Text(
            snapshot.reviewSuggestion,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.42,
              fontWeight: FontWeight.w700,
              color: Color(0xFF5F6472),
            ),
          ),
        ],
      ),
    );
  }
}

class FeynmanErrorCard extends StatelessWidget {
  const FeynmanErrorCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return FeynmanSurfaceCard(
      color: const Color(0xFFFFF8F6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bir şey ters gitti',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF221919),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Color(0xFF6F6060),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB25C58),
              side: const BorderSide(color: Color(0xFFF0C9C4)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: const Text(
              'Tekrar dene',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.6,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _HelperPill extends StatelessWidget {
  const _HelperPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F1FA),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12.2,
          fontWeight: FontWeight.w700,
          color: Color(0xFF5C6170),
        ),
      ),
    );
  }
}

class _ScoreTile extends StatelessWidget {
  const _ScoreTile({
    required this.label,
    required this.score,
    required this.color,
  });

  final String label;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = (score / 100).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F6FB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF616673),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 3, bottom: 4),
                child: Text(
                  '/100',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8B90A0),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: progress,
              backgroundColor: const Color(0xFFE6E5ED),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricMiniCard extends StatelessWidget {
  const _MetricMiniCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7FA),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.8,
              fontWeight: FontWeight.w700,
              color: Color(0xFF747988),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E2028),
            ),
          ),
        ],
      ),
    );
  }
}

class _WarningPill extends StatelessWidget {
  const _WarningPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0E9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Color(0xFFD47A4C),
        ),
      ),
    );
  }
}

class _PositivePill extends StatelessWidget {
  const _PositivePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF8F1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Color(0xFF5F9E71),
        ),
      ),
    );
  }
}

class _CompareTextBlock extends StatelessWidget {
  const _CompareTextBlock({
    required this.label,
    required this.color,
    required this.text,
  });

  final String label;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF484C58),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13.6,
              height: 1.45,
              color: Color(0xFF535967),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledBulletBlock extends StatelessWidget {
  const _LabeledBulletBlock({
    required this.title,
    required this.items,
    required this.icon,
    required this.color,
  });

  final String title;
  final List<String> items;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1B1C24),
          ),
        ),
        const SizedBox(height: 10),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, size: 17, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: Color(0xFF575D69),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
