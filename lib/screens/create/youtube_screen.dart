import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';
import 'package:url_launcher/url_launcher.dart';

class YouTubeScreen extends StatelessWidget {
  const YouTubeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const YouTubeTopicScreen();
  }
}

class YouTubeTopicScreen extends StatefulWidget {
  const YouTubeTopicScreen({super.key});

  @override
  State<YouTubeTopicScreen> createState() => _YouTubeTopicScreenState();
}

class _YouTubeTopicScreenState extends State<YouTubeTopicScreen> {
  static const List<String> _languages = [
    'Auto detect',
    'English',
    'Turkish',
    'Spanish',
    'German',
    'French',
    'Italian',
    'Portuguese',
    'Chinese',
    'Japanese',
    'Korean',
    'Arabic',
    'Russian',
  ];

  final TextEditingController _urlController = TextEditingController();
  String _selectedLanguage = _languages.first;
  bool _isLoading = false;
  GeneratedTopic? _generatedTopic;
  String? _errorMessage;

  bool get _hasValidUrl => _extractVideoId(_urlController.text.trim()) != null;

  @override
  void initState() {
    super.initState();
    _urlController.addListener(() {
      if (!mounted) return;
      setState(() {
        _errorMessage = null;
      });
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) return;
    _urlController.text = text;
    _urlController.selection = TextSelection.fromPosition(
      TextPosition(offset: _urlController.text.length),
    );
  }

  String? _extractVideoId(String input) {
    if (input.isEmpty) return null;
    final uri = Uri.tryParse(input);
    if (uri == null) return null;
    final host = uri.host.toLowerCase();
    String? id;

    final isYouTubeDomain = host == 'youtube.com' || host == 'www.youtube.com';
    final isShortDomain = host == 'youtu.be' || host == 'www.youtu.be';
    if (!isYouTubeDomain && !isShortDomain) return null;

    if (isYouTubeDomain) {
      if (uri.path == '/watch') {
        id = uri.queryParameters['v'];
      } else if (uri.pathSegments.isNotEmpty &&
          (uri.pathSegments.first == 'shorts' ||
              uri.pathSegments.first == 'embed')) {
        if (uri.pathSegments.length > 1) id = uri.pathSegments[1];
      }
    } else if (isShortDomain) {
      if (uri.pathSegments.isNotEmpty) id = uri.pathSegments.first;
    }

    if (id == null || id.isEmpty) return null;
    id = id.split('&').first;
    if (!RegExp(r'^[a-zA-Z0-9_-]{6,}$').hasMatch(id)) return null;
    return id;
  }

  Future<void> _openYoutube() async {
    final url = _urlController.text.trim();
    final id = _extractVideoId(url);
    if (id == null) {
      _setError('Please enter a valid YouTube link');
      return;
    }

    final appUri = Uri.parse('youtube://www.youtube.com/watch?v=$id');
    final webUri = Uri.parse('https://www.youtube.com/watch?v=$id');

    final openedInApp = await launchUrl(
      appUri,
      mode: LaunchMode.externalApplication,
    );
    if (openedInApp) return;

    final openedInBrowser = await launchUrl(
      webUri,
      mode: LaunchMode.externalApplication,
    );
    if (openedInBrowser) return;

    await launchUrl(webUri, mode: LaunchMode.platformDefault);
  }

  Future<void> _generateTopic() async {
    final url = _urlController.text.trim();
    final id = _extractVideoId(url);
    if (id == null) {
      _setError('Please enter a valid YouTube link');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final generated = await _simulateBackend(
        videoUrl: url,
        videoId: id,
        language: _selectedLanguage,
      );
      await ProgressTracker.addStudyMinutes(3,
          source: 'youtube_generate_topic');
      if (!mounted) return;
      setState(() => _generatedTopic = generated);
    } on TranscriptUnavailableException {
      _setError('Transcript not available for this video.');
    } catch (_) {
      _setError('Video analysis failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<GeneratedTopic> _simulateBackend({
    required String videoUrl,
    required String videoId,
    required String language,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final lower = videoId.toLowerCase();
    if (lower.contains('notranscript')) throw TranscriptUnavailableException();
    if (lower.contains('fail')) throw Exception('analysis_failed');

    await Future<void>.delayed(const Duration(milliseconds: 900));
    final normalizedLang =
        language == 'Auto detect' ? 'Auto-detected' : language;
    final topic = GeneratedTopic.fromVideoId(videoId, normalizedLang);
    return topic.copyWith(
      summary: '${topic.summary} Source: $videoUrl. Language: $normalizedLang.',
    );
  }

  void _setError(String message) {
    if (!mounted) return;
    setState(() => _errorMessage = message);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveAsNote() async {
    final generated = _generatedTopic;
    if (generated == null) return;
    addGeneratedLibraryWork(title: generated.title);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LibraryScreen()),
    );
  }

  Future<void> _editNote() async {
    final generated = _generatedTopic;
    if (generated == null) return;
    final titleController = TextEditingController(text: generated.title);
    final summaryController = TextEditingController(text: generated.summary);

    final updated = await showModalBottomSheet<GeneratedTopic>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF6F7FB),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD2D6DF),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Edit Note',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Topic title',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: summaryController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Summary',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(ctx).pop(
                        generated.copyWith(
                          title: titleController.text.trim(),
                          summary: summaryController.text.trim(),
                        ),
                      );
                    },
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    titleController.dispose();
    summaryController.dispose();
    if (updated != null && mounted) setState(() => _generatedTopic = updated);
  }

  void _generateFlashcards() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Flashcards generated (preview).')),
    );
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF1F2F7),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Generate from YouTube',
          style: TextStyle(
            fontSize: 33,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2A2E36),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    YouTubeUrlInput(
                      controller: _urlController,
                      onChanged: (_) => setState(() {}),
                      onPasteTap: _pasteFromClipboard,
                    ),
                    const SizedBox(height: 16),
                    LanguageSelector(
                      selectedLanguage: _selectedLanguage,
                      options: _languages,
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _selectedLanguage = value);
                      },
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3F3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFF4CECE)),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Color(0xFF8E3A3A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (_isLoading) ...[
                      const SizedBox(height: 12),
                      const _LoadingCard(message: 'Analyzing video...'),
                    ],
                    const SizedBox(height: 14),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      child: _generatedTopic == null
                          ? const SizedBox.shrink()
                          : Column(
                              key: ValueKey(_generatedTopic!.title),
                              children: [
                                TopicResultCard(topic: _generatedTopic!),
                                const SizedBox(height: 10),
                                _ResultActions(
                                  onSave: _saveAsNote,
                                  onEdit: _editNote,
                                  onFlashcards: _generateFlashcards,
                                  onCancel: _cancel,
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F7),
                border: Border(top: BorderSide(color: Color(0xFFDDE1EA))),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openYoutube,
                      icon: const Icon(Icons.smart_display_rounded),
                      label: const Text(
                        'Open YouTube App',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GenerateTopicButton(
                    enabled: _hasValidUrl && !_isLoading,
                    loading: _isLoading,
                    onTap: _generateTopic,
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

class YouTubeUrlInput extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onPasteTap;

  const YouTubeUrlInput({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onPasteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.smart_display_rounded, color: Color(0xFFFF5C4D)),
            SizedBox(width: 8),
            Text(
              'Enter YouTube URL',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1F2430),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: _boxDecoration(),
          child: TextField(
            key: const Key('youtubeUrlField'),
            controller: controller,
            keyboardType: TextInputType.url,
            onChanged: onChanged,
            decoration: const InputDecoration(
              hintText: 'https://youtube.com/...',
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: PasteLinkButton(onTap: onPasteTap),
        ),
      ],
    );
  }

  BoxDecoration _boxDecoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2D3138), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF4A4E56),
            offset: Offset(0, 7),
            blurRadius: 0,
            spreadRadius: -3,
          ),
        ],
      );
}

class PasteLinkButton extends StatelessWidget {
  final VoidCallback onTap;
  const PasteLinkButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.content_paste_go_rounded, size: 16),
      label: const Text('Paste link'),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFF1F2430), width: 1.6),
        backgroundColor: Colors.white,
      ),
    );
  }
}

class LanguageSelector extends StatelessWidget {
  final String selectedLanguage;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const LanguageSelector({
    super.key,
    required this.selectedLanguage,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.translate_rounded, size: 20, color: Color(0xFF222733)),
            SizedBox(width: 8),
            Text(
              'Topic generate language',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1F2430),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF2E3138), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF4A4E56),
                offset: Offset(0, 8),
                blurRadius: 0,
                spreadRadius: -3,
              ),
            ],
          ),
          child: DropdownButtonFormField<String>(
            key: const Key('youtubeLanguageDropdown'),
            initialValue: selectedLanguage,
            isExpanded: true,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              prefixIcon: Icon(Icons.auto_awesome_mosaic_rounded),
            ),
            items: options
                .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class GenerateTopicButton extends StatelessWidget {
  final bool enabled;
  final bool loading;
  final VoidCallback onTap;

  const GenerateTopicButton({
    super.key,
    required this.enabled,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: enabled ? 1 : .75,
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton.icon(
          key: const Key('youtubeGenerateButton'),
          onPressed: enabled ? onTap : null,
          icon: loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.auto_awesome_rounded, size: 18),
          label: Text(loading ? 'Analyzing video...' : 'Generate Topic'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF9498A3),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFAFB2BC),
            disabledForegroundColor: Colors.white,
            textStyle:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}

class TopicResultCard extends StatelessWidget {
  final GeneratedTopic topic;

  const TopicResultCard({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE2EC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A141A2A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Topic',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6A7182),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            topic.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E2433),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Summary',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6A7182),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            topic.summary,
            style: const TextStyle(
              fontSize: 15,
              height: 1.35,
              color: Color(0xFF2D3446),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Key points',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6A7182),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          for (final p in topic.keyPoints)
            Text(
              '- $p',
              style: const TextStyle(
                fontSize: 15,
                height: 1.35,
                color: Color(0xFF2D3446),
              ),
            ),
        ],
      ),
    );
  }
}

class _ResultActions extends StatelessWidget {
  final VoidCallback onSave;
  final VoidCallback onEdit;
  final VoidCallback onFlashcards;
  final VoidCallback onCancel;

  const _ResultActions({
    required this.onSave,
    required this.onEdit,
    required this.onFlashcards,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _button(context, 'Save as Note', onSave, filled: true),
        _button(context, 'Edit Note', onEdit),
        _button(context, 'Generate Flashcards', onFlashcards),
        _button(context, 'Cancel', onCancel),
      ],
    );
  }

  Widget _button(
    BuildContext context,
    String text,
    VoidCallback onTap, {
    bool filled = false,
  }) {
    final width = (MediaQuery.of(context).size.width - 14 * 2 - 10 - 12) / 2;
    return SizedBox(
      width: width,
      child: filled
          ? ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
              ),
              child: Text(text, textAlign: TextAlign.center),
            )
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
              ),
              child: Text(text, textAlign: TextAlign.center),
            ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final String message;
  const _LoadingCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD2DEFA)),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text(
            message,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF2D3854),
            ),
          ),
        ],
      ),
    );
  }
}

class TranscriptUnavailableException implements Exception {}

class GeneratedTopic {
  final String title;
  final String summary;
  final List<String> keyPoints;

  const GeneratedTopic({
    required this.title,
    required this.summary,
    required this.keyPoints,
  });

  GeneratedTopic copyWith({
    String? title,
    String? summary,
    List<String>? keyPoints,
  }) {
    return GeneratedTopic(
      title: title ?? this.title,
      summary: summary ?? this.summary,
      keyPoints: keyPoints ?? this.keyPoints,
    );
  }

  factory GeneratedTopic.fromVideoId(String id, String language) {
    final base = id.replaceAll(RegExp(r'[_-]+'), ' ').trim();
    final titleSeed = base.isEmpty ? 'Introduction to Neural Networks' : base;
    final title = titleSeed
        .split(' ')
        .where((e) => e.isNotEmpty)
        .map((e) => '${e[0].toUpperCase()}${e.substring(1).toLowerCase()}')
        .join(' ');
    return GeneratedTopic(
      title: title,
      summary:
          'This video explains $title with a structured overview in $language output.',
      keyPoints: const [
        'Input layer',
        'Hidden layers',
        'Activation functions',
        'Model training',
      ],
    );
  }
}
