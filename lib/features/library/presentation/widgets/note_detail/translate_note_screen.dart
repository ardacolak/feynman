part of '../../screens/note_detail_screen.dart';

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
            initialValue: _selectedLanguageCode,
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
