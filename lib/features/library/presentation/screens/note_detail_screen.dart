import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/presentation/providers/ai_action_controller.dart';
import 'package:ogrenme_ui_clone/features/ai/presentation/widgets/ai_action_sheet.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language_options.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/application/library_ai_service.dart';
import 'package:ogrenme_ui_clone/features/library/application/long_document_note_context_builder.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/localization/formatters.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/flashcard_demo_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/folder_picker_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/mind_map_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/quiz_practice_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/widgets/premium_feature_gate.dart';
import 'package:provider/provider.dart';

part '../widgets/note_detail/detail_body.dart';
part '../widgets/note_detail/detail_header_actions.dart';
part '../widgets/note_detail/smart_notes_section.dart';
part '../widgets/note_detail/detail_text_sections.dart';
part '../widgets/note_detail/detail_source_sections.dart';
part '../widgets/note_detail/study_action_sections.dart';
part '../widgets/note_detail/study_action_card.dart';
part '../widgets/note_detail/study_action_palette.dart';
part '../widgets/note_detail/study_action_decorations.dart';
part '../widgets/note_detail/study_artwork_flashcards_quiz.dart';
part '../widgets/note_detail/study_artwork_mind_map.dart';
part '../widgets/note_detail/study_artwork_transcript.dart';
part '../widgets/note_detail/study_artwork_translate_edit.dart';
part '../widgets/note_detail/detail_info_sections.dart';
part '../widgets/note_detail/transcript_screen.dart';
part '../widgets/note_detail/translate_note_screen.dart';
part '../widgets/note_detail/edit_notes_screen.dart';
part '../widgets/note_detail/ask_ai_sheet.dart';
part '../widgets/note_detail/note_text_helpers.dart';

typedef PremiumFeatureAccessHandler = Future<bool> Function(
  BuildContext context,
  PremiumFeature feature,
);

class NoteDetailScreen extends StatefulWidget {
  final LibraryWork note;
  final LibraryAiService? aiService;
  final PremiumFeatureAccessHandler? premiumFeatureAccessHandler;

  const NoteDetailScreen({
    super.key,
    required this.note,
    this.aiService,
    this.premiumFeatureAccessHandler,
  });

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late LibraryWork _note;
  late final AiActionController _feynmanController;
  List<LibraryFolderOption> _folders = <LibraryFolderOption>[
    LibraryFolderOption.allNotes(),
  ];
  List<LibraryAiChatMessage> _askAiMessages = const <LibraryAiChatMessage>[];
  bool _feynmanMode = true;
  String? _lastFeynmanFingerprint;

  bool get _premiumAiActionsVisible {
    final service = widget.aiService ?? LibraryAiService.instance;
    return AppEnvironment.shouldExposePremiumNoteActions(
      runtimeConfigured: service.isConfigured,
    );
  }

  @override
  void initState() {
    super.initState();
    _note = widget.note;
    _feynmanController = AiActionController();
    _loadFolders();
  }

  @override
  void dispose() {
    _feynmanController.dispose();
    super.dispose();
  }

  Future<void> _loadFolders() async {
    final loaded = await FolderPickerScreen.loadFolders();
    if (!mounted) return;
    setState(() => _folders = loaded);
  }

  String _folderNameById(String folderId) {
    if (folderId == LibraryStore.allNotesId) {
      return context.l10n.allNotes;
    }
    for (final folder in _folders) {
      if (folder.id == folderId) return folder.name;
    }
    return context.l10n.allNotes;
  }

  Future<void> _openAddToFolder() async {
    final counts = <String, int>{
      LibraryFolderOption.allNotesId:
          _note.folderId == LibraryFolderOption.allNotesId ? 1 : 0,
      for (final folder in _folders.where((entry) => !entry.isDefault))
        folder.id: _note.folderId == folder.id ? 1 : 0,
    };

    final result = await Navigator.of(context).push<FolderPickerResult>(
      MaterialPageRoute(
        builder: (_) => FolderPickerScreen(
          initialFolders: _folders,
          selectedFolderId: _note.folderId,
          noteCounts: counts,
        ),
      ),
    );
    if (result == null || !mounted) return;
    final selected = result.folders.firstWhere(
      (entry) => entry.id == result.selectedFolderId,
      orElse: LibraryFolderOption.allNotes,
    );
    final updated = _note.copyWith(folderId: selected.id);
    await LibraryStore.instance.updateWork(updated);
    if (!mounted) return;
    setState(() {
      _folders = result.folders;
      _note = updated;
    });
  }

  Future<void> _openEdit() async {
    final updated = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => _EditNotesScreen(initialText: _note.editableBody),
      ),
    );
    if (updated == null || !mounted) return;
    final next = _note.copyWith(editableBody: updated);
    await LibraryStore.instance.updateWork(next);
    if (!mounted) return;
    setState(() {
      _note = next;
      _lastFeynmanFingerprint = null;
    });
  }

  Future<void> _deleteNote() async {
    await LibraryStore.instance.deleteWork(_note.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _openMoreActions() async {
    final action = await showModalBottomSheet<_DetailAction>(
      context: context,
      backgroundColor: const Color(0xFFF7F8FC),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4D7E1),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  leading: const Icon(Icons.edit_note_rounded),
                  title: Text(context.l10n.editNotesAction),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_DetailAction.edit),
                ),
                ListTile(
                  leading: const Icon(Icons.folder_open_rounded),
                  title: Text(context.l10n.moveToFolderAction),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_DetailAction.move),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFD55663),
                  ),
                  title: Text(
                    context.l10n.delete,
                    style: const TextStyle(color: Color(0xFFD55663)),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_DetailAction.delete),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;
    switch (action) {
      case _DetailAction.edit:
        await _openEdit();
        break;
      case _DetailAction.move:
        await _openAddToFolder();
        break;
      case _DetailAction.delete:
        await _confirmDelete();
        break;
      case null:
        break;
    }
  }

  Future<void> _confirmDelete() async {
    final approved = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: Text(context.l10n.delete),
              content: Text(context.l10n.deleteNoteMessage(_note.title)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFD55663),
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(context.l10n.delete),
                ),
              ],
            );
          },
        ) ??
        false;
    if (!approved || !mounted) return;
    await _deleteNote();
  }

  Future<void> _openAskAi() async {
    final allowed =
        await (widget.premiumFeatureAccessHandler ?? ensurePremiumFeatureAccess)
            .call(context, PremiumFeature.askAi);
    if (!allowed || !mounted) return;

    final result = await showModalBottomSheet<List<LibraryAiChatMessage>>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => _AskAiSheet(
        note: _note,
        initialMessages: _askAiMessages,
        aiService: widget.aiService ?? LibraryAiService.instance,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _feynmanMode = false;
      _askAiMessages = result;
    });
  }

  Future<void> _openTranslate() async {
    final allowed =
        await (widget.premiumFeatureAccessHandler ?? ensurePremiumFeatureAccess)
            .call(context, PremiumFeature.noteTranslation);
    if (!allowed || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TranslateNoteScreen(
          note: _note,
          aiService: widget.aiService ?? LibraryAiService.instance,
        ),
      ),
    );
  }

  String _feynmanFingerprint() {
    return [
      _note.title,
      _note.summary,
      _note.editableBody,
      _note.transcript,
    ].join('||');
  }

  Future<void> _ensureFeynmanExplanation() async {
    final currentFingerprint = _feynmanFingerprint();
    final existingResult = _feynmanController.result;
    final hasFreshResult = _lastFeynmanFingerprint == currentFingerprint &&
        existingResult?.action == AiAction.generateFeynmanExplanation &&
        (existingResult?.text.trim().isNotEmpty ?? false);
    if (hasFreshResult || _feynmanController.isLoading) return;
    _lastFeynmanFingerprint = currentFingerprint;
    final context = await LongDocumentNoteContextBuilder.build(
      note: _note,
      targetChunks: 8,
      debugFlow: 'feynman.note_detail',
    );
    await _feynmanController.generateFeynmanExplanationFromNote(
      context: context,
    );
  }

  Future<void> _activateFeynmanMode() async {
    if (!_feynmanMode && mounted) {
      setState(() => _feynmanMode = true);
    }
    await _ensureFeynmanExplanation();
  }

  Future<void> _openExplainNote() async {
    await _activateFeynmanMode();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return ChangeNotifierProvider<AiActionController>.value(
          value: _feynmanController,
          child: Consumer<AiActionController>(
            builder: (context, controller, _) {
              return AiActionSheet(
                title: 'Explain with Feynman',
                controller: controller,
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5F8),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: _DetailBody(
                    note: _note,
                    dateText:
                        AppFormatters.shortDateTime(context, _note.dateTime),
                    folderName: _folderNameById(_note.folderId),
                    feynmanMode: _feynmanMode,
                    feynmanExplanation: _feynmanController.result?.action ==
                            AiAction.generateFeynmanExplanation
                        ? _feynmanController.result?.text
                        : null,
                    feynmanLoading: _feynmanController.isLoading,
                    feynmanError: _feynmanController.failure?.message,
                    onBack: () => Navigator.of(context).pop(),
                    onMore: _openMoreActions,
                    onAddTo: _openAddToFolder,
                    onFlashcards: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const FlashcardDemoScreen(),
                      ),
                    ),
                    onQuiz: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const QuizPracticeScreen(),
                      ),
                    ),
                    onMindMap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MindMapScreen(note: _note),
                      ),
                    ),
                    onTranscript: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            _TranscriptScreen(text: _note.transcript),
                      ),
                    ),
                    onTranslate:
                        _premiumAiActionsVisible ? _openTranslate : null,
                    onExplain:
                        _premiumAiActionsVisible ? _openExplainNote : null,
                    onEdit: _openEdit,
                    showPremiumAiActions: _premiumAiActionsVisible,
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: _BottomModes(
                  feynmanMode: _feynmanMode,
                  showAskAi: _premiumAiActionsVisible,
                  onAskAi: _openAskAi,
                  onFeynman: _activateFeynmanMode,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _DetailAction { edit, move, delete }
