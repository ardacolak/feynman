import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/feynman/feynman_hero_art.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/screens/feynman/feynman_explore_screen.dart';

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
  }

  @override
  void dispose() {
    _topicController.removeListener(_refresh);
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
    final heroWidth = (width * 0.58).clamp(210.0, 278.0).toDouble();
    final middleGap = (mq.size.height * 0.24).clamp(130.0, 230.0).toDouble();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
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
                        SizedBox(height: width < 380 ? 32 : 50),
                        FeynmanPromptHeroBadge(width: heroWidth),
                        const SizedBox(height: 34),
                        const Text(
                          'What topic do you\nwant to explore\ntoday?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF121216),
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            height: 1.08,
                            letterSpacing: -0.8,
                          ),
                        ),
                        SizedBox(height: middleGap),
                        _PromptNotesShortcut(onTap: _openFromNotes),
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedPadding(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                padding: EdgeInsets.fromLTRB(
                  24,
                  0,
                  24,
                  bottomInset > 0 ? bottomInset + 14 : 18,
                ),
                child: _PromptComposer(
                  controller: _topicController,
                  focusNode: _topicFocusNode,
                  enabled: _canSubmit,
                  onSubmit: _submitTopic,
                ),
              ),
            ],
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
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('feynmanPromptComposer'),
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).requestFocus(focusNode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F3F4),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            ShaderMask(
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
            IconButton(
              key: const Key('feynmanPromptSubmitButton'),
              onPressed: enabled ? onSubmit : null,
              icon: Icon(
                Icons.arrow_forward_rounded,
                size: 34,
                color:
                    enabled ? const Color(0xFFA6C6C4) : const Color(0xFFD0D5D7),
              ),
              splashRadius: 22,
            ),
          ],
        ),
      ),
    );
  }
}
