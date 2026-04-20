import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/feynman/presentation/widgets/feynman_hero_art.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/features/feynman/presentation/screens/feynman_explore_screen.dart';

class FeynmanTopicPromptScreen extends StatefulWidget {
  const FeynmanTopicPromptScreen({super.key});

  @override
  State<FeynmanTopicPromptScreen> createState() =>
      _FeynmanTopicPromptScreenState();
}

class _FeynmanTopicPromptScreenState extends State<FeynmanTopicPromptScreen> {
  final TextEditingController _topicController = TextEditingController();
  final FocusNode _topicFocusNode = FocusNode();

  bool get _canSubmit => _topicController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _topicController.addListener(_refresh);
    _topicFocusNode.addListener(_refresh);
  }

  @override
  void dispose() {
    _topicController.removeListener(_refresh);
    _topicFocusNode.removeListener(_refresh);
    _topicController.dispose();
    _topicFocusNode.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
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
        FeynmanExploreScreen(
          initialTopic: topic,
          autoStart: true,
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
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final bottomInset = mq.viewInsets.bottom;
    final composerEngaged =
        _topicFocusNode.hasFocus || _canSubmit || bottomInset > 0;
    final heroWidth = (width * (composerEngaged ? 0.52 : 0.58))
        .clamp(196.0, 278.0)
        .toDouble();
    final middleGap = (mq.size.height * 0.24).clamp(130.0, 230.0).toDouble();
    final collapsedGap = (middleGap * 0.48).clamp(72.0, 132.0).toDouble();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: mq.size.height - mq.padding.top - 132,
                        ),
                        child: Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutCubic,
                              height: width < 380
                                  ? (composerEngaged ? 20 : 32)
                                  : (composerEngaged ? 28 : 50),
                            ),
                            AnimatedSlide(
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutCubic,
                              offset: Offset(0, composerEngaged ? -0.045 : 0),
                              child: AnimatedScale(
                                duration: const Duration(milliseconds: 320),
                                curve: Curves.easeOutCubic,
                                scale: composerEngaged ? 0.94 : 1,
                                child: FeynmanPromptHeroBadge(width: heroWidth),
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutCubic,
                              height: composerEngaged ? 20 : 34,
                            ),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              style: TextStyle(
                                color: const Color(0xFF121216),
                                fontSize: composerEngaged ? 30 : 34,
                                fontWeight: FontWeight.w900,
                                height: 1.08,
                                letterSpacing: composerEngaged ? -0.55 : -0.8,
                              ),
                              textAlign: TextAlign.center,
                              child: const Text(
                                'What topic do you\nwant to explore\ntoday?',
                                textAlign: TextAlign.center,
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutCubic,
                              height:
                                  composerEngaged ? collapsedGap : middleGap,
                            ),
                            ClipRect(
                              child: AnimatedAlign(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                heightFactor: composerEngaged ? 0 : 1,
                                child: AnimatedOpacity(
                                  duration: const Duration(milliseconds: 180),
                                  curve: Curves.easeOut,
                                  opacity: composerEngaged ? 0 : 1,
                                  child: AnimatedSlide(
                                    duration: const Duration(milliseconds: 240),
                                    curve: Curves.easeOutCubic,
                                    offset: composerEngaged
                                        ? const Offset(0, -0.08)
                                        : Offset.zero,
                                    child: _PromptNotesShortcut(
                                      onTap: _openFromNotes,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AnimatedPadding(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.fromLTRB(
                      24,
                      0,
                      24,
                      bottomInset > 0
                          ? bottomInset + 14
                          : composerEngaged
                              ? 22
                              : 18,
                    ),
                    child: AnimatedSlide(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      offset: Offset(0, composerEngaged ? -0.015 : 0),
                      child: _PromptComposer(
                        controller: _topicController,
                        focusNode: _topicFocusNode,
                        enabled: _canSubmit,
                        focused: _topicFocusNode.hasFocus,
                        onSubmit: _submitTopic,
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 16,
                top: 10,
                child: _PromptBackButton(
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromptBackButton extends StatelessWidget {
  const _PromptBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('feynmanPromptBackButton'),
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7FA),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFF0E9FF),
              width: 1.1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 22,
                spreadRadius: -12,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            size: 24,
            color: Color(0xFF22242C),
          ),
        ),
      ),
    );
  }
}

class _PromptNotesShortcut extends StatelessWidget {
  const _PromptNotesShortcut({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Or from your notes',
              style: TextStyle(
                color: Color(0xFF3C3B45),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 14),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 28,
              color: Color(0xFFAE82FB),
            ),
            const SizedBox(width: 12),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF6F6F8),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 18,
                    spreadRadius: -10,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: const Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.note_alt_outlined,
                    size: 26,
                    color: Color(0xFF2F313D),
                  ),
                  Positioned(
                    right: 9,
                    bottom: 10,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: 11,
                      color: Color(0xFF8F63FB),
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

class _PromptComposer extends StatelessWidget {
  const _PromptComposer({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.focused,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final bool focused;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final actionTint = Color.lerp(
      const Color(0xFFD0D5D7),
      const Color(0xFFA6C6C4),
      enabled ? 1 : (focused ? 0.48 : 0),
    )!;
    final shellColor =
        focused ? const Color(0xFFFFFEFF) : const Color(0xFFF3F3F4);
    final shellBorder = focused ? const Color(0xFFE5D9FB) : Colors.transparent;

    return GestureDetector(
      key: const Key('feynmanPromptComposer'),
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).requestFocus(focusNode),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        scale: focused ? 1.01 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: focused ? 20 : 18,
            vertical: focused ? 12 : 10,
          ),
          decoration: BoxDecoration(
            color: shellColor,
            gradient: focused
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFFEFF),
                      Color(0xFFF8F5FF),
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(focused ? 26 : 22),
            border: Border.all(color: shellBorder, width: 1.2),
            boxShadow: [
              BoxShadow(
                color:
                    focused ? const Color(0x1C9E57FF) : const Color(0x0D000000),
                blurRadius: focused ? 28 : 14,
                spreadRadius: focused ? -8 : -10,
                offset: Offset(0, focused ? 14 : 8),
              ),
            ],
          ),
          child: Row(
            children: [
              AnimatedSlide(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                offset: Offset(0, focused ? -0.06 : 0),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  scale: focused ? 1.06 : 1,
                  child: ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF6E72FF), Color(0xFF9E57FF)],
                    ).createShader(bounds),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 28,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  key: const Key('feynmanPromptTopicInput'),
                  controller: controller,
                  focusNode: focusNode,
                  onTap: () => FocusScope.of(context).requestFocus(focusNode),
                  onSubmitted: (_) => onSubmit(),
                  style: const TextStyle(
                    color: Color(0xFF17181E),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Enter any topic',
                    hintStyle: TextStyle(
                      color: Color(0xFF17181E),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: enabled
                      ? const Color(0xFFE9F3F1)
                      : focused
                          ? const Color(0xFFF2F3F7)
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: IconButton(
                  key: const Key('feynmanPromptSubmitButton'),
                  onPressed: enabled ? onSubmit : null,
                  splashRadius: 22,
                  icon: AnimatedRotation(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    turns: enabled ? 0 : (focused ? -0.015 : 0),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 28,
                      color: actionTint,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
