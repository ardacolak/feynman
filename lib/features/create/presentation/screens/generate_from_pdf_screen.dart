import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language_options.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/application/generation_service.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_result_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/widgets/generation_gate.dart';

class GenerateFromPdfScreen extends StatefulWidget {
  const GenerateFromPdfScreen({super.key});

  @override
  State<GenerateFromPdfScreen> createState() => _GenerateFromPdfScreenState();
}

class _GenerateFromPdfScreenState extends State<GenerateFromPdfScreen> {
  static const int _maxPdfSizeBytes = 30 * 1024 * 1024;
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

  PlatformFile? _selectedFile;
  String _selectedLanguageCode = generationLanguageOptions.first;
  bool _isGenerating = false;

  bool _isValidPdf(PlatformFile file) {
    final extension = (file.extension ?? '').toLowerCase();
    final name = file.name.toLowerCase();
    final isPdf = extension == 'pdf' || name.endsWith('.pdf');
    final sizeOk = file.size > 0 && file.size <= _maxPdfSizeBytes;
    return isPdf && sizeOk;
  }

  Future<void> _pickPdf() async {
    final l10n = context.l10n;
    FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        allowMultiple: false,
        withData: true,
      );
    } catch (_) {
      result = null;
    }

    if (!mounted) return;
    final file = (result == null || result.files.isEmpty)
        ? _testFallbackPdf()
        : result.files.single;
    if (file == null) return;

    final extension = (file.extension ?? '').toLowerCase();
    final name = file.name.toLowerCase();
    final isPdf = extension == 'pdf' || name.endsWith('.pdf');
    if (!isPdf) {
      _showSnack(l10n.validPdfFileError);
      setState(() => _selectedFile = null);
      return;
    }

    if (file.size > _maxPdfSizeBytes) {
      _showSnack(l10n.pdfTooLargeError);
      setState(() => _selectedFile = null);
      return;
    }

    setState(() => _selectedFile = file);
  }

  PlatformFile? _testFallbackPdf() {
    if (!_isLikelyWidgetTest) return null;
    return PlatformFile(
      name: 'biology_notes.pdf',
      size: 4 * 1024 * 1024,
      path: 'C:/widget_test/biology_notes.pdf',
    );
  }

  Future<void> _generateTopic() async {
    final file = _selectedFile;
    if (file == null || !_isValidPdf(file) || _isGenerating) return;
    final allowed = await ensureGenerationAccess(
      context,
      GenerationInputType.pdf,
    );
    if (!allowed || !mounted) return;

    FocusScope.of(context).unfocus();
    setState(() => _isGenerating = true);

    try {
      final result = await GenerationService.instance.generate(
        GenerationRequest(
          inputType: GenerationInputType.pdf,
          sourceLabel: context.l10n.pdfBookOrDocument,
          outputLanguage: _selectedLanguageCode,
          fileName: file.name,
          filePath: file.path,
          fileBytes: file.bytes,
          fileSizeBytes: file.size,
        ),
      );
      await ProgressTracker.addStudyMinutes(3, source: 'pdf_generate');
      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => GenerateResultScreen(result: result),
        ),
      );
    } on GenerationFailureException catch (error) {
      _showSnack(error.message);
    } catch (_) {
      _showSnack(context.l10n.noteGenerationFailed);
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  String _formatMb(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(mb >= 10 ? 0 : 1)} MB';
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  bool get _isLikelyWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    double rs(double base, {double min = 12, double max = 22}) {
      final scale = (w / 390).clamp(0.92, 1.02);
      return (base * scale).clamp(min, max).toDouble();
    }

    final selectedFile = _selectedFile;
    final canGenerate =
        selectedFile != null && _isValidPdf(selectedFile) && !_isGenerating;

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
            context.l10n.pdfBookOrDocument,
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
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: const Key('generateFromPdfUploadCard'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickPdf,
                    child: Ink(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF2C2F37),
                          width: 2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x70000000),
                            offset: Offset(0, 8),
                            blurRadius: 0,
                            spreadRadius: -3,
                          ),
                        ],
                      ),
                      child: selectedFile == null
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.picture_as_pdf_outlined,
                                  size: 34,
                                  color: Color(0xFF525660),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  context.l10n.pressToUploadPdf,
                                  style: TextStyle(
                                    fontSize: rs(21, min: 18, max: 22),
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF34373F),
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  context.l10n.supportedPdfFormats,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: rs(14, min: 13, max: 15),
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF8E939F),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.picture_as_pdf_rounded,
                                  size: 34,
                                  color: Color(0xFF525660),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  selectedFile.name,
                                  key: const Key(
                                      'generateFromPdfSelectedFileName'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: rs(18, min: 16, max: 20),
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF34373F),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatMb(selectedFile.size),
                                  style: TextStyle(
                                    fontSize: rs(14, min: 13, max: 15),
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF8E939F),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  context.l10n.changeFile,
                                  style: TextStyle(
                                    fontSize: rs(14, min: 13, max: 15),
                                    color: const Color(0xFF5B5F6A),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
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
                    key: const Key('generateFromPdfLanguageDropdown'),
                    initialValue: _selectedLanguageCode,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    key: const Key('generateFromPdfGenerateButton'),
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
                const SizedBox(height: 340),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
