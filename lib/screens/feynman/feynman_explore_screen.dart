import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/generate_result_screen.dart';

class FeynmanExploreScreen extends StatefulWidget {
  const FeynmanExploreScreen({super.key});

  @override
  State<FeynmanExploreScreen> createState() => _FeynmanExploreScreenState();
}

class _FeynmanExploreScreenState extends State<FeynmanExploreScreen>
    with TickerProviderStateMixin {
  final TextEditingController _topicController = TextEditingController();
  final FocusNode _topicFocusNode = FocusNode();
  late final AnimationController _floatController;
  late final AnimationController _introController;

  bool get _canSubmit => _topicController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
    _topicController.addListener(() {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _topicController.dispose();
    _topicFocusNode.dispose();
    _floatController.dispose();
    _introController.dispose();
    super.dispose();
  }

  void _openFromNotes() {
    Navigator.of(context).push(_buildRoute(const LibraryScreen()));
  }

  void _submitTopic() {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) return;
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      _buildRoute(
        GenerateResultScreen(
          source: 'Feynman AI',
          seedText: 'Generated Topic from $topic',
        ),
      ),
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

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    double rs(double base, {double min = 12, double max = 22}) {
      final scale = (w / 390).clamp(0.92, 1.02);
      return (base * scale).clamp(min, max).toDouble();
    }

    final viewInsetsBottom = MediaQuery.of(context).viewInsets.bottom;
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
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
                          child: Column(
                            children: [
                              const SizedBox(height: 36),
                              Transform.translate(
                                offset: Offset(0, bob),
                                child: const _RaccoonHeroBadge(
                                  key: Key('feynmanHero'),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'What topic do you\nwant to explore\ntoday?',
                                key: const Key('feynmanHeadline'),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: rs(22, min: 19, max: 23),
                                  height: 1.14,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF111217),
                                  letterSpacing: -0.35,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 270),
                              InkWell(
                                key: const Key('feynmanNotesShortcut'),
                                borderRadius: BorderRadius.circular(14),
                                onTap: _openFromNotes,
                                child: Ink(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Or from your notes',
                                            style: TextStyle(
                                              color: const Color(0xFF4E5058),
                                              fontSize:
                                                  rs(17, min: 15, max: 18),
                                              fontWeight: FontWeight.w700,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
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
                                            borderRadius:
                                                BorderRadius.circular(9),
                                            border: Border.all(
                                              color: const Color(0xFFE6E8F0),
                                            ),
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
                                ),
                              ),
                              const SizedBox(height: 18),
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
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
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
                                  controller: _topicController,
                                  focusNode: _topicFocusNode,
                                  onSubmitted: (_) => _submitTopic(),
                                  decoration: InputDecoration(
                                    hintText: 'Enter any topic',
                                    hintStyle: TextStyle(
                                      color: const Color(0xFF5A5B62),
                                      fontWeight: FontWeight.w700,
                                      fontSize: rs(16, min: 14, max: 16),
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                key: const Key('feynmanSubmitButton'),
                                onPressed: _canSubmit ? _submitTopic : null,
                                icon: Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 30,
                                  color: _canSubmit
                                      ? const Color(0xFF8A8C95)
                                      : const Color(0xFFBFC2C8),
                                ),
                                splashRadius: 20,
                              ),
                            ],
                          ),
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

class _RaccoonHeroBadge extends StatelessWidget {
  const _RaccoonHeroBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 172,
      height: 172,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFAA89F8), Color(0xFF8C6CEB)],
          radius: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8F73E8).withValues(alpha: 0.4),
            blurRadius: 0,
            spreadRadius: 13,
          ),
          BoxShadow(
            color: const Color(0xFF8F73E8).withValues(alpha: 0.24),
            blurRadius: 0,
            spreadRadius: 23,
          ),
        ],
      ),
      child: const Center(child: _CuteRaccoon()),
    );
  }
}

class _CuteRaccoon extends StatelessWidget {
  const _CuteRaccoon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 128,
      height: 128,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 8,
            top: 10,
            child: _ear(),
          ),
          Positioned(
            right: 8,
            top: 10,
            child: _ear(),
          ),
          Positioned(
            left: 10,
            right: 10,
            top: 22,
            child: Container(
              height: 84,
              decoration: BoxDecoration(
                color: const Color(0xFFBFAFA2),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: const Color(0xFF5B4C44), width: 3),
              ),
            ),
          ),
          Positioned(
            left: 21,
            right: 21,
            top: 47,
            child: Container(
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFF5D4F47),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            left: 38,
            top: 55,
            child: _eye(),
          ),
          Positioned(
            right: 38,
            top: 55,
            child: _eye(),
          ),
          const Positioned(
            left: 54,
            top: 69,
            child: Icon(
              Icons.favorite_rounded,
              color: Color(0xFFF28E69),
              size: 20,
            ),
          ),
          Positioned(
            left: 20,
            top: 72,
            child: _cheek(),
          ),
          Positioned(
            right: 20,
            top: 72,
            child: _cheek(),
          ),
        ],
      ),
    );
  }

  Widget _ear() {
    return Container(
      width: 26,
      height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFFBBAA9C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF5B4C44), width: 2.6),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: 12,
          height: 11,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF2B296),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _eye() {
    return Container(
      width: 15,
      height: 15,
      decoration: const BoxDecoration(
        color: Color(0xFF2B2623),
        shape: BoxShape.circle,
      ),
      child: const Align(
        alignment: Alignment(-0.15, -0.2),
        child: SizedBox(
          width: 5.8,
          height: 5.8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFFFEF7EC),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cheek() {
    return Container(
      width: 11,
      height: 8,
      decoration: BoxDecoration(
        color: const Color(0xFFF3A286),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
