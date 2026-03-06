import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';
import 'package:ogrenme_ui_clone/screens/create/generate_result_screen.dart';

class CaptureTextImageScreen extends StatefulWidget {
  const CaptureTextImageScreen({super.key});

  @override
  State<CaptureTextImageScreen> createState() => _CaptureTextImageScreenState();
}

class _CaptureTextImageScreenState extends State<CaptureTextImageScreen> {
  final TextEditingController _textController = TextEditingController();
  bool _capturedImage = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _captureImage() {
    setState(() => _capturedImage = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mock image captured')),
    );
  }

  void _pasteExampleText() {
    _textController.text =
        'This is sample captured text from a textbook paragraph.';
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sample text pasted')),
    );
  }

  Future<void> _generate() async {
    final text = _textController.text.trim();
    if (!_capturedImage && text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Capture an image or enter text first')),
      );
      return;
    }

    await ProgressTracker.addStudyMinutes(
      3,
      source: 'capture_text_image_generate',
    );
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GenerateResultScreen(
          source: 'Capture Text or Image',
          seedText: text.isNotEmpty ? text : 'Captured image notes',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Capture Text or Image')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    key: const Key('captureImageButton'),
                    onPressed: _captureImage,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Capture Image'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('pasteTextButton'),
                    onPressed: _pasteExampleText,
                    icon: const Icon(Icons.paste_rounded),
                    label: const Text('Paste Text'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_capturedImage)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F5FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD8E0FF)),
                ),
                child: const Text(
                  'Image captured successfully (mock).',
                  style: TextStyle(fontWeight: FontWeight.w600),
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
                  hintText: 'Paste or type text here...',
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
                onPressed: _generate,
                child: const Text('Generate Topic'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
