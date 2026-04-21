import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/presentation/providers/ai_action_controller.dart';
import 'package:ogrenme_ui_clone/features/ai/presentation/widgets/ai_action_sheet.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language_options.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/application/generation_service.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_result_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/generation_access_service.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/widgets/generation_gate.dart';
import 'package:provider/provider.dart';

class GenerateFromTextScreen extends StatefulWidget {
  const GenerateFromTextScreen({super.key});

  @override
  State<GenerateFromTextScreen> createState() => _GenerateFromTextScreenState();
}

class _GenerateFromTextScreenState extends State<GenerateFromTextScreen> {
  static const int _minLength = 20;
  // ignore: unused_field
  static const List<String> _languages = [
    'Auto detect',
    'English',
    'Türkçe',
    'Español',
    'Deutsch',
    'Français',
    'Italiano',
    'Português',
    'العربية',
    'Русский',
    '日本語',
    '中文',
  ];

  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _selectedLanguageCode = generationLanguageOptions.first;
  bool _isGenerating = false;

  bool isValidInput(String value) => value.trim().length >= _minLength;

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final clipboardText = data?.text?.trim() ?? '';
    if (!mounted) return;

    if (clipboardText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.clipboardEmpty)),
      );
      return;
    }

    _textController.text = clipboardText;
    _textController.selection = TextSelection.fromPosition(
      TextPosition(offset: _textController.text.length),
    );
  }

  Future<void> _generateTopic() async {
    final enteredText = _textController.text.trim();
    if (!isValidInput(enteredText) || _isGenerating) return;
    final allowed = await ensureGenerationAccess(
      context,
      GenerationInputType.text,
    );
    if (!allowed || !mounted) return;

    FocusScope.of(context).unfocus();
    setState(() => _isGenerating = true);

    try {
      final result = await GenerationService.instance.generate(
        GenerationRequest(
          inputType: GenerationInputType.text,
          sourceLabel: context.l10n.customText,
          outputLanguage: _selectedLanguageCode,
          text: enteredText,
        ),
      );
      await GenerationAccessService.instance.recordSuccessfulGeneration(
        GenerationInputType.text,
      );
      await ProgressTracker.addStudyMinutes(3, source: 'custom_text_generate');
      if (!mounted) return;

      setState(() => _isGenerating = false);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => GenerateResultScreen(result: result),
        ),
      );
    } finally {
      if (mounted && _isGenerating) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _runCreateAiAction(
    BuildContext aiContext,
    AiAction action,
  ) async {
    final input = _textController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add text before using AI.')),
      );
      return;
    }

    final controller = aiContext.read<AiActionController>();
    final AiResult? result;
    switch (action) {
      case AiAction.summarizeText:
        result = await controller.summarizeText(input);
        break;
      case AiAction.simplifyText:
        result = await controller.simplifyText(input);
        break;
      case AiAction.suggestTitle:
        result = await controller.suggestTitle(input);
        break;
      case AiAction.explainText:
      case AiAction.generateQuiz:
      case AiAction.generateFlashcards:
      case AiAction.askAboutNote:
      case AiAction.generateFeynmanExplanation:
      case AiAction.evaluateExplanation:
      case AiAction.coachFollowUp:
      case AiAction.generateReviewPlan:
      case AiAction.generateNoteFromSource:
        return;
    }

    if (!mounted) return;
    final failure = controller.failure;
    if (result == null && failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.userMessage)),
      );
      return;
    }
    if (result == null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return AiActionSheet(
          title: action.label,
          result: result,
          primaryActionLabel:
              action == AiAction.suggestTitle ? 'Copy title' : 'Use result',
          onPrimaryAction: () async {
            if (action == AiAction.suggestTitle) {
              await Clipboard.setData(ClipboardData(text: result!.text));
            } else {
              _textController.text = result!.text;
              _textController.selection = TextSelection.fromPosition(
                TextPosition(offset: _textController.text.length),
              );
            }
            if (mounted) Navigator.of(context).pop();
          },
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

    final trimmed = _textController.text.trim();
    final isInputValid = isValidInput(trimmed);
    final canGenerate = isInputValid && !_isGenerating;
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F2F7),
        appBar: AppBar(
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          backgroundColor: const Color(0xFFF2F2F7),
          centerTitle: true,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(
            context.l10n.customText,
            style: TextStyle(
              fontSize: rs(19, min: 18, max: 20),
              fontWeight: FontWeight.w800,
              color: const Color(0xFF3A3A3F),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, thickness: 1, color: Color(0xFFD9D9DE)),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.text_snippet_outlined,
                            size: 19,
                            color: Color(0xFF23242A),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.l10n.enterYourText,
                              style: TextStyle(
                                fontSize: rs(17, min: 16, max: 18),
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF22242B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 280,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFC9CCD4),
                            width: 1.8,
                          ),
                        ),
                        child: TextField(
                          key: const Key('generateFromTextInput'),
                          controller: _textController,
                          focusNode: _focusNode,
                          expands: true,
                          maxLines: null,
                          textAlignVertical: TextAlignVertical.top,
                          decoration: InputDecoration(
                            hintText: context.l10n.typeOrPasteTextHere,
                            hintStyle: TextStyle(
                              color: const Color(0xFF656A77),
                              fontWeight: FontWeight.w500,
                              fontSize: rs(15, min: 14, max: 16),
                            ),
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.fromLTRB(14, 14, 14, 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: const Color(0xFF2A2D36),
                              width: 1.8,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x70000000),
                                offset: Offset(0, 4),
                                blurRadius: 0,
                                spreadRadius: -2,
                              ),
                            ],
                          ),
                          child: InkWell(
                            key: const Key('generateFromTextPasteButton'),
                            borderRadius: BorderRadius.circular(11),
                            onTap: _pasteFromClipboard,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.content_paste_rounded,
                                    size: 16,
                                    color: Color(0xFF3C3F46),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    context.l10n.pasteText,
                                    style: TextStyle(
                                      fontSize: rs(15, min: 14, max: 16),
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF4C4F57),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (trimmed.isNotEmpty && !isInputValid) ...[
                        const SizedBox(height: 8),
                        Text(
                          context.l10n.atLeastCharactersError(
                            _minLength,
                            trimmed.length,
                          ),
                          style: TextStyle(
                            fontSize: rs(13, min: 12, max: 14),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF7A7F8C),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      ChangeNotifierProvider(
                        create: (_) => AiActionController(),
                        child: Builder(
                          builder: (aiContext) {
                            return _CreateAiActionBar(
                              enabled: trimmed.isNotEmpty,
                              onSummarize: () => _runCreateAiAction(
                                aiContext,
                                AiAction.summarizeText,
                              ),
                              onSimplify: () => _runCreateAiAction(
                                aiContext,
                                AiAction.simplifyText,
                              ),
                              onSuggestTitle: () => _runCreateAiAction(
                                aiContext,
                                AiAction.suggestTitle,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          const Icon(
                            Icons.translate_rounded,
                            size: 19,
                            color: Color(0xFF23242A),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.l10n.topicGenerateLanguage,
                              style: TextStyle(
                                fontSize: rs(17, min: 16, max: 18),
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF22242B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF2B2E37),
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x70000000),
                              offset: Offset(0, 7),
                              blurRadius: 0,
                              spreadRadius: -3,
                            ),
                          ],
                        ),
                        child: DropdownButtonFormField<String>(
                          key: const Key('generateFromTextLanguageDropdown'),
                          initialValue: _selectedLanguageCode,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            prefixIcon: Icon(
                              Icons.language_rounded,
                              color: Color(0xFF7A7EA4),
                            ),
                          ),
                          style: TextStyle(
                            fontSize: rs(16, min: 15, max: 17),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF20242C),
                          ),
                          dropdownColor: Colors.white,
                          icon: const Icon(Icons.expand_more_rounded),
                          items: generationLanguageOptions
                              .map(
                                (language) => DropdownMenuItem<String>(
                                  value: language,
                                  child: Text(
                                    generationLanguageDropdownLabel(
                                      context,
                                      language,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => _selectedLanguageCode = value);
                          },
                        ),
                      ),
                      const SizedBox(height: 200),
                    ],
                  ),
                ),
              ),
              AnimatedPadding(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                padding: EdgeInsets.only(bottom: keyboardInset > 0 ? 8 : 0),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF2F2F7),
                    border: Border(top: BorderSide(color: Color(0xFFD8DADF))),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        key: const Key('generateFromTextButton'),
                        onPressed: canGenerate ? _generateTopic : null,
                        icon: _isGenerating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.auto_awesome_outlined, size: 20),
                        label: Text(
                          _isGenerating
                              ? context.l10n.generating
                              : context.l10n.generateTopic,
                        ),
                        style: ElevatedButton.styleFrom(
                          elevation: canGenerate ? 3 : 0,
                          shadowColor: const Color(0x4A000000),
                          backgroundColor: const Color(0xFF3A3D44),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFA9AAAD),
                          disabledForegroundColor: const Color(0xFFE4E5E7),
                          side: BorderSide(
                            color: canGenerate
                                ? const Color(0xFF2E3138)
                                : const Color(0xFF8B8C91),
                            width: 1.6,
                          ),
                          textStyle: TextStyle(
                            fontSize: rs(17, min: 16, max: 18),
                            fontWeight: FontWeight.w800,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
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

class _CreateAiActionBar extends StatelessWidget {
  const _CreateAiActionBar({
    required this.enabled,
    required this.onSummarize,
    required this.onSimplify,
    required this.onSuggestTitle,
  });

  final bool enabled;
  final VoidCallback onSummarize;
  final VoidCallback onSimplify;
  final VoidCallback onSuggestTitle;

  @override
  Widget build(BuildContext context) {
    return Consumer<AiActionController>(
      builder: (context, controller, _) {
        final busy = controller.isLoading;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _AiChipButton(
              key: const Key('createAiSummarizeButton'),
              icon: Icons.short_text_rounded,
              label: busy && controller.runningAction == AiAction.summarizeText
                  ? 'Summarizing'
                  : 'Summarize with AI',
              enabled: enabled && !busy,
              onTap: onSummarize,
            ),
            _AiChipButton(
              key: const Key('createAiSimplifyButton'),
              icon: Icons.school_rounded,
              label: busy && controller.runningAction == AiAction.simplifyText
                  ? 'Simplifying'
                  : 'Simplify',
              enabled: enabled && !busy,
              onTap: onSimplify,
            ),
            _AiChipButton(
              key: const Key('createAiSuggestTitleButton'),
              icon: Icons.title_rounded,
              label: busy && controller.runningAction == AiAction.suggestTitle
                  ? 'Thinking'
                  : 'Suggest title',
              enabled: enabled && !busy,
              onTap: onSuggestTitle,
            ),
          ],
        );
      },
    );
  }
}

class _AiChipButton extends StatelessWidget {
  const _AiChipButton({
    super.key,
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onPressed: enabled ? onTap : null,
      labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      backgroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFFD4DAE6)),
    );
  }
}
