import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/create/generation_language.dart';
import 'package:ogrenme_ui_clone/create/generation_language_options.dart';
import 'package:ogrenme_ui_clone/create/generation_models.dart';
import 'package:ogrenme_ui_clone/library/library_ai_service.dart';
import 'package:ogrenme_ui_clone/library/library_store.dart';
import 'package:ogrenme_ui_clone/localization/formatters.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/screens/library/flashcards_screen.dart';
import 'package:ogrenme_ui_clone/screens/library/folder_picker_screen.dart';
import 'package:ogrenme_ui_clone/screens/library/note_quiz_screen.dart';
import 'package:ogrenme_ui_clone/subscription/premium_feature_gate.dart';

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
  List<LibraryFolderOption> _folders = <LibraryFolderOption>[
    LibraryFolderOption.allNotes(),
  ];
  List<LibraryAiChatMessage> _askAiMessages = const <LibraryAiChatMessage>[];
  bool _feynmanMode = true;

  @override
  void initState() {
    super.initState();
    _note = widget.note;
    _loadFolders();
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
    setState(() => _note = next);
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
                  onTap: () => Navigator.of(sheetContext).pop(_DetailAction.edit),
                ),
                ListTile(
                  leading: const Icon(Icons.folder_open_rounded),
                  title: Text(context.l10n.moveToFolderAction),
                  onTap: () => Navigator.of(sheetContext).pop(_DetailAction.move),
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
    final allowed = await (widget.premiumFeatureAccessHandler ??
            ensurePremiumFeatureAccess)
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
    final allowed = await (widget.premiumFeatureAccessHandler ??
            ensurePremiumFeatureAccess)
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
                    dateText: AppFormatters.shortDateTime(context, _note.dateTime),
                    folderName: _folderNameById(_note.folderId),
                    feynmanMode: _feynmanMode,
                    onBack: () => Navigator.of(context).pop(),
                    onMore: _openMoreActions,
                    onAddTo: _openAddToFolder,
                    onFlashcards: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => FlashcardsScreen(note: _note),
                      ),
                    ),
                    onQuiz: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => NoteQuizScreen(note: _note),
                      ),
                    ),
                    onMindMap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => _MindMapScreen(note: _note),
                      ),
                    ),
                    onTranscript: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => _TranscriptScreen(text: _note.transcript),
                      ),
                    ),
                    onTranslate: _openTranslate,
                    onEdit: _openEdit,
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: _BottomModes(
                  feynmanMode: _feynmanMode,
                  onAskAi: _openAskAi,
                  onFeynman: () => setState(() => _feynmanMode = true),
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

class _DetailBody extends StatelessWidget {
  final LibraryWork note;
  final String dateText;
  final String folderName;
  final bool feynmanMode;
  final VoidCallback onBack;
  final VoidCallback onMore;
  final VoidCallback onAddTo;
  final VoidCallback onFlashcards;
  final VoidCallback onQuiz;
  final VoidCallback onMindMap;
  final VoidCallback onTranscript;
  final VoidCallback onTranslate;
  final VoidCallback onEdit;

  const _DetailBody({
    required this.note,
    required this.dateText,
    required this.folderName,
    required this.feynmanMode,
    required this.onBack,
    required this.onMore,
    required this.onAddTo,
    required this.onFlashcards,
    required this.onQuiz,
    required this.onMindMap,
    required this.onTranscript,
    required this.onTranslate,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final summary = _resolvedSummary(context, note);
    final keyPoints = _resolvedKeyPoints(note);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const Spacer(),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFECEEF7),
                borderRadius: BorderRadius.circular(17),
              ),
              alignment: Alignment.center,
              child: const Text('\u{1F9E0}', style: TextStyle(fontSize: 18)),
            ),
            const Spacer(),
            IconButton(
              onPressed: onMore,
              icon: const Icon(Icons.more_horiz_rounded),
            ),
          ],
        ),
        Text(
          note.title,
          key: const Key('noteDetailTitle'),
          style: const TextStyle(
            fontSize: 24,
            height: 1.15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                dateText,
                style: const TextStyle(
                  color: Color(0xFF7D8495),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  key: const Key('noteDetailAddToButton'),
                  onTap: onAddTo,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 190),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.folder_rounded,
                          size: 16,
                          color: Color(0xFF8A90EA),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            context.l10n.addToFolderLabel(folderName),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SectionActions(
          title: context.l10n.memoryPracticeSection,
          children: [
            _ActionCard(
              key: const Key('noteActionFlashcards'),
              title: context.l10n.flashcardsFeature,
              icon: Icons.style_rounded,
              color: const Color(0xFFBEEBFA),
              onTap: onFlashcards,
            ),
            _ActionCard(
              key: const Key('noteActionQuiz'),
              title: context.l10n.quizFeature,
              icon: Icons.quiz_outlined,
              color: const Color(0xFFF7BFD2),
              onTap: onQuiz,
            ),
          ],
        ),
        const SizedBox(height: 10),
        _SectionActions(
          title: context.l10n.visualSection,
          children: [
            _ActionCard(
              key: const Key('noteActionMindMap'),
              title: context.l10n.mindMapFeature,
              icon: Icons.account_tree_outlined,
              color: const Color(0xFFF8E9B2),
              onTap: onMindMap,
            ),
            _ActionCard(
              key: const Key('noteActionTranscript'),
              title: context.l10n.transcriptFeature,
              icon: Icons.description_outlined,
              color: const Color(0xFFF7E2A5),
              onTap: onTranscript,
            ),
          ],
        ),
        const SizedBox(height: 10),
        _SectionActions(
          title: context.l10n.actionsSection,
          children: [
            _ActionCard(
              key: const Key('noteActionTranslate'),
              title: context.l10n.translateFeatureLabel,
              icon: Icons.translate_rounded,
              color: const Color(0xFFE5DDFB),
              onTap: onTranslate,
            ),
            _ActionCard(
              key: const Key('noteActionEdit'),
              title: context.l10n.editNotesAction,
              icon: Icons.edit_note_rounded,
              color: const Color(0xFFE9E3FB),
              onTap: onEdit,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          context.l10n.smartNotesSectionTitle,
          key: const Key('noteSmartNotesSection'),
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFDDE3EE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SourceChip(
                    label: note.source,
                    color: const Color(0xFFE9F6FB),
                    textColor: const Color(0xFF2783A1),
                  ),
                  _SourceChip(
                    label: folderName,
                    color: const Color(0xFFF2ECFF),
                    textColor: const Color(0xFF6B56BC),
                  ),
                  _SourceChip(
                    label: dateText,
                    color: const Color(0xFFF5F6FA),
                    textColor: const Color(0xFF586074),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                feynmanMode ? summary : note.title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF131722),
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                feynmanMode ? summary : note.editableBody,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Color(0xFF2C3140),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _InfoSection(
          title: context.l10n.keyPointsSectionTitle,
          child: keyPoints.isEmpty
              ? _InfoEmptyState(message: context.l10n.noteKeyPointsEmptyState)
              : Column(
                  children: keyPoints
                      .map(
                        (point) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                margin: const EdgeInsets.only(top: 1),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F4ED),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Color(0xFF2E8D5B),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  point,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    height: 1.45,
                                    color: Color(0xFF242833),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        const SizedBox(height: 12),
        _InfoSection(
          title: context.l10n.noteBodySectionTitle,
          child: Text(
            note.editableBody.trim().isEmpty
                ? context.l10n.noteBodyEmptyState
                : note.editableBody,
            style: const TextStyle(
              fontSize: 14,
              height: 1.52,
              color: Color(0xFF242833),
            ),
          ),
        ),
        if (note.sourceMetadata.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoSection(
            title: context.l10n.sourceMetadataSectionTitle,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: note.sourceMetadata.entries
                  .map(
                    (entry) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F8FC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE1E5EF)),
                      ),
                      child: Text(
                        '${entry.key}: ${entry.value}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF4B5263),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
        if (note.citations.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoSection(
            title: context.l10n.sourceReferencesSectionTitle,
            child: Column(
              children: note.citations
                  .map(
                    (citation) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFDDE3EE)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            citation.label,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF3D4558),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            citation.snippet,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.45,
                              color: Color(0xFF4C5468),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
        if (note.transcript.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoSection(
            title: context.l10n.transcriptPreviewSectionTitle,
            child: Text(
              _previewTranscript(note.transcript),
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF50586C),
              ),
            ),
          ),
        ],
        const SizedBox(height: 100),
      ],
    );
  }
}

class _SectionActions extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionActions({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: children[0]),
            const SizedBox(width: 8),
            Expanded(child: children[1]),
          ],
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD4D9E4), width: 1.4),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF363E50)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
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

class _SourceChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _SourceChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _InfoSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDDE3EE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF42C8E6),
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _InfoEmptyState extends StatelessWidget {
  final String message;

  const _InfoEmptyState({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: const TextStyle(
        fontSize: 14,
        height: 1.45,
        color: Color(0xFF6E7587),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _BottomModes extends StatelessWidget {
  final bool feynmanMode;
  final VoidCallback onAskAi;
  final VoidCallback onFeynman;

  const _BottomModes({
    required this.feynmanMode,
    required this.onAskAi,
    required this.onFeynman,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD8DCE6)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              key: const Key('noteBottomAskAi'),
              text: context.l10n.askAiFeatureLabel,
              icon: Icons.auto_awesome_rounded,
              active: !feynmanMode,
              color: const Color(0xFFF5EEDB),
              onTap: onAskAi,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ModeButton(
              key: const Key('noteBottomFeynman'),
              text: context.l10n.feynmanModeLabel,
              icon: Icons.psychology_alt_outlined,
              active: feynmanMode,
              color: const Color(0xFFD7F4CB),
              onTap: onFeynman,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _ModeButton({
    super.key,
    required this.text,
    required this.icon,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Ink(
        height: 42,
        decoration: BoxDecoration(
          color: active ? color : const Color(0xFFF6F7FA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFD9DDE7)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: const Color(0xFF3C4252)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MindMapScreen extends StatelessWidget {
  final LibraryWork note;

  const _MindMapScreen({
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    final nodes = _buildMindMapNodes(context, note);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mindMapFeature),
      ),
      body: InteractiveViewer(
        constrained: false,
        boundaryMargin: const EdgeInsets.all(120),
        minScale: 0.7,
        maxScale: 2.1,
        child: SizedBox(
          width: 920,
          height: 760,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _MindMapPainter(nodes: nodes),
                ),
              ),
              for (final node in nodes)
                Positioned(
                  left: node.offset.dx,
                  top: node.offset.dy,
                  child: _MindMapCard(node: node),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MindMapNode {
  final int id;
  final int? parentId;
  final Offset offset;
  final String label;
  final Color color;
  final Size size;

  const _MindMapNode({
    required this.id,
    required this.parentId,
    required this.offset,
    required this.label,
    required this.color,
    required this.size,
  });
}

List<_MindMapNode> _buildMindMapNodes(BuildContext context, LibraryWork note) {
  final summary = _resolvedSummary(context, note);
  final keyPoints = _resolvedKeyPoints(note).take(4).toList();
  final citations = note.citations.take(2).map((entry) => entry.label).toList();

  const rootSize = Size(220, 84);
  const childSize = Size(190, 76);
  const leafSize = Size(170, 68);
  final nodes = <_MindMapNode>[
    _MindMapNode(
      id: 0,
      parentId: null,
      offset: const Offset(350, 320),
      label: note.title,
      color: const Color(0xFFDDE9FF),
      size: rootSize,
    ),
    _MindMapNode(
      id: 1,
      parentId: 0,
      offset: const Offset(350, 120),
      label: summary,
      color: const Color(0xFFF9E7D1),
      size: childSize,
    ),
  ];

  final pointOffsets = <Offset>[
    const Offset(90, 230),
    const Offset(600, 230),
    const Offset(90, 470),
    const Offset(600, 470),
  ];
  for (int index = 0; index < keyPoints.length; index++) {
    nodes.add(
      _MindMapNode(
        id: 2 + index,
        parentId: 0,
        offset: pointOffsets[index],
        label: keyPoints[index],
        color: const Color(0xFFE0F7E8),
        size: childSize,
      ),
    );
  }

  for (int index = 0; index < citations.length; index++) {
    nodes.add(
      _MindMapNode(
        id: 10 + index,
        parentId: 1,
        offset: Offset(220 + (index * 260), 620),
        label: citations[index],
        color: const Color(0xFFEDE4FF),
        size: leafSize,
      ),
    );
  }

  return nodes;
}

class _MindMapPainter extends CustomPainter {
  final List<_MindMapNode> nodes;

  const _MindMapPainter({
    required this.nodes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCFD7EA)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    final byId = <int, _MindMapNode>{for (final node in nodes) node.id: node};
    for (final node in nodes) {
      final parentId = node.parentId;
      if (parentId == null) continue;
      final parent = byId[parentId];
      if (parent == null) continue;
      final start =
          parent.offset + Offset(parent.size.width / 2, parent.size.height / 2);
      final end =
          node.offset + Offset(node.size.width / 2, node.size.height / 2);
      final midX = (start.dx + end.dx) / 2;
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(midX, start.dy, midX, end.dy, end.dx, end.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MindMapPainter oldDelegate) {
    return oldDelegate.nodes != nodes;
  }
}

class _MindMapCard extends StatelessWidget {
  final _MindMapNode node;

  const _MindMapCard({
    required this.node,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: node.size.width,
      height: node.size.height,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: node.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD1D7E7), width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, 8),
            spreadRadius: -10,
          ),
        ],
      ),
      child: Center(
        child: Text(
          node.label,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14.5,
            height: 1.35,
            fontWeight: FontWeight.w700,
            color: Color(0xFF283041),
          ),
        ),
      ),
    );
  }
}

class _TranscriptScreen extends StatelessWidget {
  final String text;

  const _TranscriptScreen({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.transcriptFeature)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(
          text,
          style: const TextStyle(height: 1.5),
        ),
      ),
    );
  }
}

class TranslateNoteScreen extends StatefulWidget {
  final LibraryWork note;
  final LibraryAiService aiService;

  const TranslateNoteScreen({
    super.key,
    required this.note,
    required this.aiService,
  });

  @override
  State<TranslateNoteScreen> createState() => _TranslateNoteScreenState();
}

class _TranslateNoteScreenState extends State<TranslateNoteScreen> {
  String _selectedLanguageCode = 'en';
  NoteTranslationPreview? _preview;
  String? _errorText;
  bool _isGenerating = false;
  bool _isSaving = false;

  List<String> get _availableLanguages => generationLanguageOptions
      .where((code) => code != 'auto')
      .toList(growable: false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selectedLanguageCode != 'en') return;
    final preferred = normalizeGenerationLanguageCode(
      Localizations.localeOf(context).languageCode,
    );
    if (preferred != 'auto') {
      _selectedLanguageCode = preferred;
    }
  }

  Future<void> _generatePreview() async {
    setState(() {
      _isGenerating = true;
      _errorText = null;
    });
    try {
      final preview = await widget.aiService.translateNote(
        note: widget.note,
        targetLanguageCode: _selectedLanguageCode,
      );
      if (!mounted) return;
      setState(() => _preview = preview);
    } on GenerationFailureException catch (error) {
      if (!mounted) return;
      setState(() => _errorText = error.message);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorText = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _saveCopy() async {
    final preview = _preview;
    if (preview == null) return;
    setState(() => _isSaving = true);
    final locale = Localizations.localeOf(context);
    final targetLabel = generationLanguageLabelForLocale(
      locale,
      preview.targetLanguageCode,
    );
    try {
      final created = await addGeneratedLibraryWork(
        title: '${widget.note.title} ($targetLabel)',
        source: context.l10n.translatedCopySourceLabel,
        transcript: preview.transcript,
        editableBody: preview.editableBody,
        summary: preview.summary,
        keyPoints: preview.keyPoints,
        sourceMetadata: <String, String>{
          ...widget.note.sourceMetadata,
          context.l10n.translationSourceNoteMetadataLabel: widget.note.id,
          context.l10n.translationTargetLanguageMetadataLabel: targetLabel,
        },
        citations: widget.note.citations,
        thumbnailType: widget.note.thumbnailType,
        folderId: widget.note.folderId,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.translationSavedSnackbar(created.title)),
        ),
      );
      Navigator.of(context).pop(created);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.translateFeatureLabel),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            key: const Key('translateLanguageDropdown'),
            value: _selectedLanguageCode,
            items: _availableLanguages
                .map(
                  (code) => DropdownMenuItem<String>(
                    value: code,
                    child: Text(generationLanguageLabelForLocale(locale, code)),
                  ),
                )
                .toList(growable: false),
            onChanged: _isGenerating
                ? null
                : (value) {
                    if (value == null) return;
                    setState(() => _selectedLanguageCode = value);
                  },
            decoration: InputDecoration(
              labelText: context.l10n.translationLanguageLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              key: const Key('translateGenerateButton'),
              onPressed: _isGenerating ? null : _generatePreview,
              icon: _isGenerating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(
                _isGenerating
                    ? context.l10n.translationGeneratingLabel
                    : context.l10n.translationGeneratePreviewLabel,
              ),
            ),
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorText!,
              style: const TextStyle(
                color: Color(0xFFB3261E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (_preview != null) ...[
            const SizedBox(height: 18),
            _InfoSection(
              title: context.l10n.translationPreviewTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _preview!.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _preview!.summary,
                    style: const TextStyle(height: 1.45),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _InfoSection(
              title: context.l10n.keyPointsSectionTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _preview!.keyPoints
                    .map(
                      (point) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('- $point'),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
            _InfoSection(
              title: context.l10n.noteBodySectionTitle,
              child: Text(_preview!.editableBody),
            ),
            const SizedBox(height: 12),
            _InfoSection(
              title: context.l10n.transcriptFeature,
              child: Text(_preview!.transcript),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton(
                key: const Key('translateSaveCopyButton'),
                onPressed: _isSaving ? null : _saveCopy,
                child: Text(
                  _isSaving
                      ? context.l10n.savingTranslatedCopyLabel
                      : context.l10n.saveTranslatedCopyLabel,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EditNotesScreen extends StatefulWidget {
  final String initialText;

  const _EditNotesScreen({
    required this.initialText,
  });

  @override
  State<_EditNotesScreen> createState() => _EditNotesScreenState();
}

class _EditNotesScreenState extends State<_EditNotesScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.editNotesAction)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
                child: Text(context.l10n.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AskAiSheet extends StatefulWidget {
  final LibraryWork note;
  final List<LibraryAiChatMessage> initialMessages;
  final LibraryAiService aiService;

  const _AskAiSheet({
    required this.note,
    required this.initialMessages,
    required this.aiService,
  });

  @override
  State<_AskAiSheet> createState() => _AskAiSheetState();
}

class _AskAiSheetState extends State<_AskAiSheet> {
  late final TextEditingController _controller;
  late final ScrollController _scrollController;
  late List<LibraryAiChatMessage> _messages;
  bool _isSending = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _scrollController = ScrollController();
    _messages = List<LibraryAiChatMessage>.from(widget.initialMessages);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _isSending) return;
    final history = List<LibraryAiChatMessage>.from(_messages);
    setState(() {
      _messages = <LibraryAiChatMessage>[
        ..._messages,
        LibraryAiChatMessage(
          role: LibraryAiChatRole.user,
          text: question,
        ),
      ];
      _controller.clear();
      _isSending = true;
      _errorText = null;
    });
    _scrollToBottom();

    try {
      final result = await widget.aiService.askNoteQuestion(
        note: widget.note,
        question: question,
        history: history,
      );
      if (!mounted) return;
      setState(() {
        _messages = <LibraryAiChatMessage>[
          ..._messages,
          LibraryAiChatMessage(
            role: LibraryAiChatRole.assistant,
            text: result.answer,
          ),
        ];
      });
      _scrollToBottom();
    } on GenerationFailureException catch (error) {
      if (!mounted) return;
      setState(() => _errorText = error.message);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorText = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 72,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF7F8FC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD4D7E1),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.askAiFeatureLabel,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(_messages),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  itemCount: _messages.length + (_isSending ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (_isSending && index == _messages.length) {
                      return const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }
                    final message = _messages[index];
                    final isUser = message.role == LibraryAiChatRole.user;
                    return Align(
                      alignment:
                          isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        key: Key('askAiMessage_$index'),
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                        ),
                        decoration: BoxDecoration(
                          color: isUser
                              ? const Color(0xFF2F3542)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isUser
                                ? const Color(0xFF2F3542)
                                : const Color(0xFFD9DEEA),
                          ),
                        ),
                        child: Text(
                          message.text,
                          style: TextStyle(
                            height: 1.4,
                            color:
                                isUser ? Colors.white : const Color(0xFF222733),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_errorText != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _errorText!,
                      style: const TextStyle(
                        color: Color(0xFFB3261E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('askAiInput'),
                        controller: _controller,
                        minLines: 1,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: context.l10n.askAiPromptHint,
                          border: const OutlineInputBorder(),
                        ),
                        onSubmitted: (_) => _submit(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      key: const Key('askAiSendButton'),
                      onPressed: _isSending ? null : _submit,
                      child: Text(context.l10n.sendPromptLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _resolvedSummary(BuildContext context, LibraryWork note) {
  final summary = note.summary.trim();
  if (summary.isNotEmpty) return summary;

  final bodyLines = note.editableBody
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && line != note.title.trim())
      .where((line) => !line.endsWith(':'))
      .toList();

  if (bodyLines.isEmpty) {
    return context.l10n.noteSummaryEmptyState;
  }

  return bodyLines.take(3).join(' ');
}

List<String> _resolvedKeyPoints(LibraryWork note) {
  if (note.keyPoints.isNotEmpty) {
    return note.keyPoints
        .map((point) => point.trim())
        .where((point) => point.isNotEmpty)
        .toList();
  }

  return note.editableBody
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.startsWith('- '))
      .map((line) => line.substring(2).trim())
      .where((line) => line.isNotEmpty)
      .take(4)
      .toList();
}

String _previewTranscript(String transcript) {
  final normalized = transcript.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (normalized.length <= 240) return normalized;
  return '${normalized.substring(0, 237).trimRight()}...';
}
