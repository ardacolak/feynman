import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';
import 'package:ogrenme_ui_clone/screens/create/generate_result_screen.dart';

class UploadAudioScreen extends StatefulWidget {
  const UploadAudioScreen({super.key});

  @override
  State<UploadAudioScreen> createState() => _UploadAudioScreenState();
}

class _UploadAudioScreenState extends State<UploadAudioScreen> {
  String? _fileName;

  void _selectFile() {
    setState(() => _fileName = 'lecture_audio_01.mp3');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Audio selected')),
    );
  }

  Future<void> _generate() async {
    if (_fileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose an audio file first')),
      );
      return;
    }

    await ProgressTracker.addStudyMinutes(3, source: 'upload_audio_generate');
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GenerateResultScreen(
          source: 'Upload Audio',
          seedText: _fileName!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Audio')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              key: const Key('uploadAudioSelect'),
              onTap: _selectFile,
              borderRadius: BorderRadius.circular(16),
              child: Ink(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F7FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFD7E7FF)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.audio_file_rounded, size: 30),
                    SizedBox(width: 12),
                    Text(
                      'Choose audio file',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _fileName ?? 'No file selected',
              style: const TextStyle(
                color: Color(0xFF667085),
                fontSize: 14,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('uploadGenerateButton'),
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
