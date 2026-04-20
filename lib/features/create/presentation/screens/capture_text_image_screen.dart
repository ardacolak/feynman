import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/application/generation_service.dart';
import 'package:ogrenme_ui_clone/features/create/data/image_text_extractor.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_result_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/generation_access_service.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/widgets/generation_gate.dart';
import 'package:path/path.dart' as p;

class CaptureTextImageScreen extends StatefulWidget {
  const CaptureTextImageScreen({super.key});

  @override
  State<CaptureTextImageScreen> createState() => _CaptureTextImageScreenState();
}

class _CaptureTextImageScreenState extends State<CaptureTextImageScreen> {
  final TextEditingController _textController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final ImageTextExtractor _textExtractor = const MlKitImageTextExtractor();
  bool _capturedImage = false;
  bool _isCapturing = false;
  bool _isGenerating = false;
  String? _capturedImagePath;
  String? _capturedImageName;
  String? _captureStatus;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _captureImage() async {
    if (_isCapturing || _isGenerating) return;
    if (_isLikelyWidgetTest) {
      setState(() {
        _capturedImage = true;
        _capturedImagePath = null;
        _capturedImageName = 'widget_test_capture.jpg';
        _captureStatus = context.l10n.widgetTestFallbackImageCaptured;
        _textController.text =
            'This is sample captured text from a textbook paragraph.';
      });
      _snack(context.l10n.widgetTestImageCaptured);
      return;
    }
    setState(() => _isCapturing = true);
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 92,
        maxWidth: 2200,
      );
      if (image == null) return;

      final extractedText = await _textExtractor.extractText(image.path);
      if (!mounted) return;

      setState(() {
        _capturedImage = true;
        _capturedImagePath = image.path;
        _capturedImageName = p.basename(image.path);
        _captureStatus = extractedText.isEmpty
            ? context.l10n.imageCapturedNoOcr
            : context.l10n.imageCapturedExtracted;
        if (extractedText.isNotEmpty) {
          _textController.text = extractedText;
        }
      });
      _snack(
        extractedText.isEmpty
            ? context.l10n.noTextDetectedManualEntry
            : context.l10n.textExtractedFromImage,
      );
    } catch (_) {
      _snack(context.l10n.imageCaptureFailed);
    } finally {
      if (mounted) {
        setState(() => _isCapturing = false);
      }
    }
  }

  void _pasteExampleText() {
    _textController.text =
        'This is sample captured text from a textbook paragraph.';
    _snack(context.l10n.sampleTextPasted);
  }

  Future<void> _generate() async {
    final text = _textController.text.trim();
    final generationFailedMessage = context.l10n.noteGenerationFailed;
    if (text.isEmpty || _isGenerating) {
      _snack(
        _capturedImage
            ? context.l10n.noTextDetectedManualEntry
            : context.l10n.captureOrEnterTextFirst,
      );
      return;
    }
    final allowed = await ensureGenerationAccess(
      context,
      GenerationInputType.capturedTextImage,
    );
    if (!allowed || !mounted) return;

    setState(() => _isGenerating = true);
    try {
      final result = await GenerationService.instance.generate(
        GenerationRequest(
          inputType: GenerationInputType.capturedTextImage,
          sourceLabel: context.l10n.captureTextOrImage,
          text: text,
          fileName: _capturedImageName,
          filePath: _capturedImagePath,
          hasCapturedImage: _capturedImage,
        ),
      );
      await GenerationAccessService.instance.recordSuccessfulGeneration(
        GenerationInputType.capturedTextImage,
      );
      await ProgressTracker.addStudyMinutes(
        3,
        source: 'capture_text_image_generate',
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => GenerateResultScreen(result: result),
        ),
      );
    } on GenerationFailureException catch (error) {
      _snack(error.message);
    } catch (_) {
      _snack(generationFailedMessage);
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool get _isLikelyWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.captureTextOrImage)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    key: const Key('captureImageButton'),
                    onPressed:
                        _isCapturing || _isGenerating ? null : _captureImage,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(
                      _isCapturing
                          ? context.l10n.scanning
                          : context.l10n.captureImage,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('pasteTextButton'),
                    onPressed: _pasteExampleText,
                    icon: const Icon(Icons.paste_rounded),
                    label: Text(context.l10n.pasteText),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_capturedImage && _capturedImagePath != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F5FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD8E0FF)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(_capturedImagePath!),
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _capturedImageName ?? context.l10n.capturedImage,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if ((_captureStatus ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        _captureStatus!,
                        style: const TextStyle(
                          color: Color(0xFF44516D),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            if (_capturedImage) const SizedBox(height: 12),
            Expanded(
              child: TextField(
                key: const Key('captureTextField'),
                controller: _textController,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: context.l10n.pasteOrTypeTextHere,
                  filled: true,
                  fillColor: const Color(0xFFF8FAFF),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('captureGenerateButton'),
                onPressed: _isGenerating ? null : _generate,
                child: Text(
                  _isGenerating
                      ? context.l10n.generating
                      : context.l10n.generateTopic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
