import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/study_activity_service.dart';
import 'package:ogrenme_ui_clone/features/feynman/application/feynman_coach_service.dart';
import 'package:ogrenme_ui_clone/features/feynman/presentation/widgets/feynman_hero_art.dart';
import 'package:ogrenme_ui_clone/features/feynman/data/live_feynman_coach_service.dart';
import 'package:ogrenme_ui_clone/features/feynman/domain/feynman_models.dart';
import 'package:ogrenme_ui_clone/features/feynman/presentation/widgets/feynman_widgets.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';

class FeynmanExploreScreen extends StatefulWidget {
  const FeynmanExploreScreen({
    super.key,
    this.initialTopic,
    this.autoStart = false,
    this.coach,
  });

  final String? initialTopic;
  final bool autoStart;
  final FeynmanCoachService? coach;

  @override
  State<FeynmanExploreScreen> createState() => _FeynmanExploreScreenState();
}

class _FeynmanExploreScreenState extends State<FeynmanExploreScreen>
    with TickerProviderStateMixin {
  final TextEditingController _topicController = TextEditingController();
  final TextEditingController _firstExplanationController =
      TextEditingController();
  final TextEditingController _rewriteController = TextEditingController();
  final FocusNode _topicFocusNode = FocusNode();
  final FocusNode _firstExplanationFocusNode = FocusNode();
  final FocusNode _rewriteFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final StudyActivityService _activityService = StudyActivityService.instance;
  late final AnimationController _floatController;
  late final AnimationController _introController;
  late final FeynmanCoachService _coach;

  late List<FeynmanTopic> _suggestedTopics;
  FeynmanViewState _viewState = FeynmanViewState.empty;
  FeynmanTopic? _selectedTopic;
  FeynmanAnalysis? _analysis;
  FeynmanSessionRecord? _completedSession;
  final List<String> _rewriteHints = <String>[];
  String? _errorMessage;
  String _loadingTitle = 'Anlatımın inceleniyor';
  String _loadingDetail =
      'Sadelik, açıklık ve bilgi boşlukları için kısa bir kontrol yapılıyor.';
  DateTime? _sessionStartedAt;

  bool get _canSelectTopic => _topicController.text.trim().isNotEmpty;
  bool get _canSubmitFirstExplanation =>
      _firstExplanationController.text.trim().isNotEmpty;
  bool get _canSubmitRewrite => _rewriteController.text.trim().isNotEmpty;
  bool get _hasInProgressWork =>
      _selectedTopic != null &&
      (_firstExplanationController.text.trim().isNotEmpty ||
          _rewriteController.text.trim().isNotEmpty ||
          _analysis != null ||
          _completedSession != null);

  @override
  void initState() {
    super.initState();
    _coach = widget.coach ?? LiveFeynmanCoachService.instance;
    _suggestedTopics = _coach.suggestedTopics();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
    _topicController.addListener(_refresh);
    _firstExplanationController.addListener(_refresh);
    _rewriteController.addListener(_refresh);
    final initialTopic = widget.initialTopic?.trim();
    if (initialTopic != null && initialTopic.isNotEmpty) {
      final topic = _coach.buildTopic(initialTopic);
      _selectedTopic = topic;
      _topicController.text = topic.title;
      if (widget.autoStart) {
        _viewState = FeynmanViewState.writing;
        _sessionStartedAt = DateTime.now();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _firstExplanationFocusNode.requestFocus();
        });
      }
    }
  }

  @override
  void dispose() {
    _topicController.removeListener(_refresh);
    _firstExplanationController.removeListener(_refresh);
    _rewriteController.removeListener(_refresh);
    _topicController.dispose();
    _firstExplanationController.dispose();
    _rewriteController.dispose();
    _topicFocusNode.dispose();
    _firstExplanationFocusNode.dispose();
    _rewriteFocusNode.dispose();
    _scrollController.dispose();
    _floatController.dispose();
    _introController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _selectTopicFromInput() async {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) return;
    if (_hasInProgressWork) {
      final confirmed = await _confirmResetFlow();
      if (!confirmed) return;
    }
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    _applyTopic(_coach.buildTopic(topic));
  }

  void _selectSuggestedTopic(FeynmanTopic topic) {
    if (_hasInProgressWork && topic.id != _selectedTopic?.id) {
      _confirmResetFlow().then((confirmed) {
        if (confirmed && mounted) {
          _applyTopic(topic);
        }
      });
      return;
    }
    _applyTopic(topic);
  }

  Future<bool> _confirmResetFlow() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Yeni konuya geçilsin mi?'),
          content: const Text(
            'Mevcut Feynman akışındaki yazıların sıfırlanacak. Yeni konuyla devam etmek istiyor musun?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Geç'),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  void _applyTopic(FeynmanTopic topic) {
    setState(() {
      _selectedTopic = topic;
      _viewState = FeynmanViewState.empty;
      _analysis = null;
      _completedSession = null;
      _errorMessage = null;
      _sessionStartedAt = null;
      _rewriteHints.clear();
      _firstExplanationController.clear();
      _rewriteController.clear();
      _topicController.text = topic.title;
    });
    _animateToTop();
  }

  void _openFromNotes() {
    Navigator.of(context).push(_buildRoute(const LibraryScreen()));
  }

  void _startLearning() {
    if (_selectedTopic == null) return;
    setState(() {
      _viewState = FeynmanViewState.writing;
      _sessionStartedAt ??= DateTime.now();
    });
    _logFeynmanEvent(
      'feynman_started',
      metadata: <String, Object?>{
        'topicId': _selectedTopic!.id,
        'topicTitle': _selectedTopic!.title,
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _firstExplanationFocusNode.requestFocus();
      _animateToEnd();
    });
  }

  Future<void> _submitFirstExplanation() async {
    if (_selectedTopic == null || !_canSubmitFirstExplanation) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loadingTitle = 'İlk anlatımın inceleniyor';
      _loadingDetail =
          'Sadelik, teknik dil yoğunluğu ve bilgi boşlukları hızlıca taranıyor.';
      _viewState = FeynmanViewState.analyzing;
      _errorMessage = null;
    });
    unawaited(
      _logFeynmanEvent(
        'first_explanation_submitted',
        metadata: <String, Object?>{
          'topicId': _selectedTopic!.id,
          'characterCount': _firstExplanationController.text.trim().length,
        },
      ),
    );
    try {
      final analysis = await _coach.analyzeFirstExplanation(
        topic: _selectedTopic!,
        explanation: _firstExplanationController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _analysis = analysis;
        _viewState = FeynmanViewState.results;
      });
      unawaited(
        _logFeynmanEvent(
          'gap_feedback_viewed',
          metadata: <String, Object?>{
            'topicId': _selectedTopic!.id,
            'gapCount': analysis.detectedGaps.length,
            'clarityScore': analysis.clarityScore,
            'simplicityScore': analysis.simplicityScore,
          },
        ),
      );
      _animateToEnd();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _viewState = FeynmanViewState.error;
        _errorMessage =
            'Analiz tamamlanamadı. Yazını kaybetmeden tekrar denemeni öneririm.';
      });
    }
  }

  void _startRewrite({FeynmanGap? focusedGap}) {
    if (_analysis == null || _selectedTopic == null) return;
    if (_rewriteController.text.trim().isEmpty) {
      _rewriteController.text = _firstExplanationController.text.trim();
    }
    if (focusedGap != null) {
      final hint = _coach.rewriteHintForGap(focusedGap);
      if (!_rewriteHints.contains(hint)) {
        _rewriteHints.add(hint);
      }
    }
    setState(() => _viewState = FeynmanViewState.rewrite);
    _logFeynmanEvent(
      'rewrite_started',
      metadata: <String, Object?>{
        'topicId': _selectedTopic!.id,
        if (focusedGap != null) 'gapId': focusedGap.id,
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _rewriteFocusNode.requestFocus();
      _animateToEnd();
    });
  }

  Future<void> _completeRewrite() async {
    if (_selectedTopic == null || _analysis == null || !_canSubmitRewrite) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loadingTitle = 'Yeni versiyon toparlanıyor';
      _loadingDetail =
          'Daha sade özet, güçlü yönler ve tekrar önerisi hazırlanıyor.';
      _viewState = FeynmanViewState.analyzing;
      _errorMessage = null;
    });
    try {
      final session = await _coach.finalizeSession(
        topic: _selectedTopic!,
        firstExplanation: _firstExplanationController.text.trim(),
        rewrittenExplanation: _rewriteController.text.trim(),
        initialAnalysis: _analysis!,
      );
      if (!mounted) return;
      setState(() {
        _completedSession = session;
        _viewState = FeynmanViewState.completed;
      });
      unawaited(
        _logFeynmanEvent(
          'rewrite_completed',
          metadata: <String, Object?>{
            'topicId': _selectedTopic!.id,
            'characterCount': _rewriteController.text.trim().length,
          },
        ),
      );
      unawaited(
        _logFeynmanEvent(
          'final_summary_viewed',
          metadata: <String, Object?>{
            'topicId': _selectedTopic!.id,
            'reviewDueDate': session.reviewDueDate.toIso8601String(),
          },
        ),
      );
      final duration = _sessionStartedAt == null
          ? 0
          : DateTime.now().difference(_sessionStartedAt!).inSeconds;
      unawaited(
        _logFeynmanEvent(
          'session_completed',
          durationSeconds: duration,
          metadata: <String, Object?>{
            'topicId': _selectedTopic!.id,
            'clarityScore': session.clarityScore,
            'simplicityScore': session.simplicityScore,
            'streakImpact': session.streakImpact,
          },
        ),
      );
      _animateToEnd();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _viewState = FeynmanViewState.error;
        _errorMessage =
            'Final özet hazırlanırken bir sorun oluştu. Yeniden yazımın duruyor, tekrar deneyebilirsin.';
      });
    }
  }

  void _retryCurrentStep() {
    setState(() {
      _viewState = _rewriteController.text.trim().isNotEmpty
          ? FeynmanViewState.rewrite
          : _analysis != null
              ? FeynmanViewState.results
              : _selectedTopic != null
                  ? FeynmanViewState.writing
                  : FeynmanViewState.empty;
      _errorMessage = null;
    });
  }

  Future<void> _logFeynmanEvent(
    String eventType, {
    int durationSeconds = 0,
    Map<String, Object?> metadata = const <String, Object?>{},
  }) async {
    try {
      await _activityService.logFeynmanEvent(
        eventType: eventType,
        title: _selectedTopic?.title ?? 'Feynman Flow',
        durationSeconds: durationSeconds,
        metadata: metadata,
      );
    } catch (_) {
      // Analytics should not block the learning flow.
    }
  }

  int get _activeStep {
    switch (_viewState) {
      case FeynmanViewState.empty:
        return 0;
      case FeynmanViewState.writing:
        return 1;
      case FeynmanViewState.analyzing:
        return _rewriteController.text.trim().isNotEmpty ? 3 : 2;
      case FeynmanViewState.results:
        return 2;
      case FeynmanViewState.rewrite:
        return 3;
      case FeynmanViewState.completed:
        return 4;
      case FeynmanViewState.error:
        return _analysis != null ? 2 : 1;
    }
  }

  void _animateToTop() => _animateScroll(0);

  void _animateToEnd() {
    if (!_scrollController.hasClients) return;
    _animateScroll(_scrollController.position.maxScrollExtent);
  }

  void _animateScroll(double offset) {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Route<dynamic> _buildRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.024),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  List<Widget> _buildDynamicContent() {
    if (_selectedTopic == null) {
      return [
        const FeynmanEmptyStateCard(),
        const SizedBox(height: 16),
        SizedBox(
          height: 188,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _suggestedTopics.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final topic = _suggestedTopics[index];
              return SizedBox(
                width: 232,
                child: FeynmanSuggestionCard(
                  topic: topic,
                  onTap: () => _selectSuggestedTopic(topic),
                ),
              );
            },
          ),
        ),
      ];
    }

    final widgets = <Widget>[
      FeynmanProgressTracker(activeStep: _activeStep),
      const SizedBox(height: 16),
      FeynmanTopicCard(
        topic: _selectedTopic!,
        onPrimaryTap:
            _viewState == FeynmanViewState.empty && _completedSession == null
                ? _startLearning
                : null,
        emphasisLabel: _stepLabel(),
      ),
    ];

    if (_viewState == FeynmanViewState.writing) {
      widgets
        ..add(const SizedBox(height: 16))
        ..add(
          FeynmanWritingPanel(
            title: 'Basit anlatım alanı',
            description:
                'Harika başlangıç. Konuyu kendi cümlelerinle, kısa ve sade şekilde anlat.',
            controller: _firstExplanationController,
            focusNode: _firstExplanationFocusNode,
            buttonLabel: 'İlk anlatımı değerlendir',
            onSubmit: _submitFirstExplanation,
            buttonKey: const Key('feynmanAnalyzeButton'),
            fieldKey: const Key('feynmanFirstExplanationInput'),
            submitEnabled: _canSubmitFirstExplanation,
          ),
        );
    }

    if (_viewState == FeynmanViewState.analyzing) {
      widgets
        ..add(const SizedBox(height: 16))
        ..add(
            FeynmanAnalyzingCard(title: _loadingTitle, detail: _loadingDetail));
    }

    if (_analysis != null &&
        (_viewState == FeynmanViewState.results ||
            _viewState == FeynmanViewState.rewrite ||
            _viewState == FeynmanViewState.completed)) {
      widgets
        ..add(const SizedBox(height: 16))
        ..add(FeynmanAnalysisCard(analysis: _analysis!))
        ..add(const SizedBox(height: 16))
        ..add(
          FeynmanGapSection(
            gaps: _analysis!.detectedGaps,
            onGapTap: (gap) => _startRewrite(focusedGap: gap),
            onRewriteTap: _startRewrite,
          ),
        );
    }

    if (_viewState == FeynmanViewState.rewrite ||
        _viewState == FeynmanViewState.completed) {
      widgets
        ..add(const SizedBox(height: 16))
        ..add(
          FeynmanWritingPanel(
            title: 'Yeniden yazma alanı',
            description:
                'Güzel ilerliyorsun. Şimdi aynı konuyu biraz daha sade, daha net ve örnekli şekilde yeniden kur.',
            controller: _rewriteController,
            focusNode: _rewriteFocusNode,
            buttonLabel: 'Final özeti oluştur',
            onSubmit: _completeRewrite,
            buttonKey: const Key('feynmanRewriteSubmitButton'),
            fieldKey: const Key('feynmanRewriteInput'),
            submitEnabled: _canSubmitRewrite,
            activeHints: _rewriteHints,
          ),
        );
    }

    if (_completedSession != null) {
      widgets
        ..add(const SizedBox(height: 16))
        ..add(
          FeynmanComparisonCard(
            firstExplanation: _completedSession!.userFirstExplanation,
            rewrittenExplanation: _completedSession!.rewrittenExplanation,
          ),
        )
        ..add(const SizedBox(height: 16))
        ..add(FeynmanFinalSummaryCard(session: _completedSession!))
        ..add(const SizedBox(height: 16))
        ..add(
          FeynmanGamificationCard(
            snapshot: _completedSession!.gamification,
            reviewDueDate: _completedSession!.reviewDueDate,
          ),
        );
    }

    if (_viewState == FeynmanViewState.error) {
      widgets
        ..add(const SizedBox(height: 16))
        ..add(
          FeynmanErrorCard(
            message: _errorMessage ??
                'Akışı tekrar başlatıp kaldığın yerden devam edebilirsin.',
            onRetry: _retryCurrentStep,
          ),
        );
    }

    return widgets;
  }

  String _stepLabel() {
    switch (_viewState) {
      case FeynmanViewState.empty:
        return 'Hazır konu';
      case FeynmanViewState.writing:
        return 'Adım 2/5';
      case FeynmanViewState.analyzing:
        return 'İşleniyor';
      case FeynmanViewState.results:
        return 'Adım 3/5';
      case FeynmanViewState.rewrite:
        return 'Adım 4/5';
      case FeynmanViewState.completed:
        return 'Tamamlandı';
      case FeynmanViewState.error:
        return 'Tekrar dene';
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final viewInsetsBottom = MediaQuery.of(context).viewInsets.bottom;

    double rs(double base, {double min = 12, double max = 22}) {
      final scale = (width / 390).clamp(0.92, 1.02);
      return (base * scale).clamp(min, max).toDouble();
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F2F4),
        body: SafeArea(
          child: AnimatedBuilder(
            animation: Listenable.merge([_floatController, _introController]),
            builder: (context, _) {
              final intro =
                  Curves.easeOutCubic.transform(_introController.value);
              final bob = math.sin(_floatController.value * math.pi * 2) * 5.5;
              return Opacity(
                opacity: intro,
                child: Transform.translate(
                  offset: Offset(0, (1 - intro) * 12),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                          child: Column(
                            children: [
                              const SizedBox(height: 18),
                              Transform.translate(
                                offset: Offset(0, bob),
                                child: const FeynmanRaccoonHeroBadge(
                                  key: Key('feynmanHero'),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Bugün hangi konuyu\nFeynman tekniğiyle\nçalışmak istiyorsun?',
                                key: const Key('feynmanHeadline'),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: rs(22, min: 19, max: 23),
                                  height: 1.14,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF111217),
                                  letterSpacing: -0.35,
                                ),
                              ),
                              const SizedBox(height: 22),
                              const FeynmanSectionHeader(
                                title: 'Feynman ile Öğren',
                                subtitle:
                                    'Konuyu sanki 10 yaşındaki birine anlatıyormuş gibi açıkla.',
                              ),
                              const SizedBox(height: 16),
                              _NotesShortcut(onTap: _openFromNotes),
                              const SizedBox(height: 16),
                              ..._buildDynamicContent(),
                              const SizedBox(height: 26),
                            ],
                          ),
                        ),
                      ),
                      AnimatedPadding(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        padding: EdgeInsets.fromLTRB(
                          20,
                          0,
                          20,
                          viewInsetsBottom > 0 ? viewInsetsBottom + 10 : 14,
                        ),
                        child: _BottomTopicComposer(
                          controller: _topicController,
                          focusNode: _topicFocusNode,
                          enabled: _canSelectTopic,
                          onSubmit: _selectTopicFromInput,
                          hintText: _selectedTopic == null
                              ? 'Yeni bir konu gir'
                              : 'Başka bir konu dene',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NotesShortcut extends StatelessWidget {
  const _NotesShortcut({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('feynmanNotesShortcut'),
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Flexible(
              child: Text(
                'Ya da notlarından seç',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Color(0xFF4E5058),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: Color(0xFFA888F4),
            ),
            const SizedBox(width: 8),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FD),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: const Color(0xFFE6E8F0)),
              ),
              child: const Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(
                    child: Icon(
                      Icons.note_alt_outlined,
                      size: 20,
                      color: Color(0xFF545A6A),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: 10,
                      color: Color(0xFF8B6BF5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomTopicComposer extends StatelessWidget {
  const _BottomTopicComposer({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.onSubmit,
    required this.hintText,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final VoidCallback onSubmit;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x17000000),
            blurRadius: 18,
            spreadRadius: -8,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            color: Color(0xFF8670F3),
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const Key('feynmanTopicInput'),
              controller: controller,
              focusNode: focusNode,
              onSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(
                  color: Color(0xFF5A5B62),
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            key: const Key('feynmanSubmitButton'),
            onPressed: enabled ? onSubmit : null,
            icon: Icon(
              Icons.arrow_forward_rounded,
              size: 30,
              color:
                  enabled ? const Color(0xFF8A8C95) : const Color(0xFFBFC2C8),
            ),
            splashRadius: 20,
          ),
        ],
      ),
    );
  }
}
