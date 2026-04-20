import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language_options.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/application/generation_service.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_result_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/widgets/generation_gate.dart';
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
  // ignore: unused_field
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
  String _selectedLanguageCode = generationLanguageOptions.first;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _urlController.addListener(() {
      if (!mounted) return;
      setState(() => _errorMessage = null);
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
    } else if (isShortDomain && uri.pathSegments.isNotEmpty) {
      id = uri.pathSegments.first;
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
      _setError(context.l10n.validYoutubeUrlError);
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
    final l10n = context.l10n;
    if (id == null) {
      _setError(l10n.validYoutubeUrlError);
      return;
    }
    final allowed = await ensureGenerationAccess(
      context,
      GenerationInputType.youtube,
    );
    if (!allowed || !mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await GenerationService.instance.generate(
        GenerationRequest(
          inputType: GenerationInputType.youtube,
          sourceLabel: context.l10n.youtubeVideo,
          outputLanguage: _selectedLanguageCode,
          url: url,
          videoId: id,
        ),
      );
      await ProgressTracker.addStudyMinutes(
        3,
        source: 'youtube_generate_topic',
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => GenerateResultScreen(result: result),
        ),
      );
    } on TranscriptUnavailableException {
      _setError(l10n.transcriptUnavailableForVideo);
    } on GenerationFailureException catch (error) {
      _setError(error.message);
    } catch (_) {
      _setError(l10n.videoAnalysisFailed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _setError(String message) {
    if (!mounted) return;
    setState(() => _errorMessage = message);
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
        title: Text(
          context.l10n.youtubeVideo,
          style: const TextStyle(
            fontSize: 24,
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
                    Text(
                      context.l10n.generateFromYoutube,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1F2430),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.l10n.youtubeDescription,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: Color(0xFF5C6272),
                      ),
                    ),
                    const SizedBox(height: 18),
                    YouTubeUrlInput(
                      controller: _urlController,
                      onChanged: (_) => setState(() {}),
                      onPasteTap: _pasteFromClipboard,
                    ),
                    const SizedBox(height: 16),
                    LanguageSelector(
                      selectedLanguage: _selectedLanguageCode,
                      options: generationLanguageOptions,
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _selectedLanguageCode = value);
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
                      label: Text(
                        context.l10n.openYoutubeApp,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GenerateTopicButton(
                    enabled: !_isLoading,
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
        Row(
          children: [
            const Icon(Icons.smart_display_rounded, color: Color(0xFFFF5C4D)),
            const SizedBox(width: 8),
            Text(
              context.l10n.enterYoutubeUrl,
              style: const TextStyle(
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
      label: Text(context.l10n.pasteLink),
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
        Row(
          children: [
            const Icon(Icons.translate_rounded,
                size: 20, color: Color(0xFF222733)),
            const SizedBox(width: 8),
            Text(
              context.l10n.topicGenerateLanguage,
              style: const TextStyle(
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
                .map(
                  (lang) => DropdownMenuItem(
                    value: lang,
                    child: Text(generationLanguageDropdownLabel(context, lang)),
                  ),
                )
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
          label: Text(
            loading ? context.l10n.analyzingVideo : context.l10n.generateTopic,
          ),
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
