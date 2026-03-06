import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';
import 'package:ogrenme_ui_clone/screens/create/generate_result_screen.dart';

class RecordAudioScreen extends StatefulWidget {
  const RecordAudioScreen({super.key});

  @override
  State<RecordAudioScreen> createState() => _RecordAudioScreenState();
}

class _RecordAudioScreenState extends State<RecordAudioScreen> {
  bool _isRecording = false;
  int _seconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleRecord() {
    if (_isRecording) {
      _timer?.cancel();
      setState(() => _isRecording = false);
      return;
    }

    setState(() => _isRecording = true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _seconds++);
    });
  }

  String get _timeLabel {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _generate() async {
    _timer?.cancel();
    setState(() => _isRecording = false);
    await ProgressTracker.addStudyMinutes(3, source: 'record_audio_generate');
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GenerateResultScreen(
          source: 'Record Audio',
          seedText: 'Recorded audio length $_timeLabel',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Record Audio')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            GestureDetector(
              key: const Key('recordAudioToggle'),
              onTap: _toggleRecord,
              child: Container(
                width: 148,
                height: 148,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isRecording
                      ? const Color(0xFFFFE1E0)
                      : const Color(0xFFF2F4F8),
                  border: Border.all(
                    color: _isRecording
                        ? const Color(0xFFEF6D62)
                        : const Color(0xFFD8DDE7),
                    width: 2,
                  ),
                ),
                child: Icon(
                  _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                  size: 70,
                  color: _isRecording
                      ? const Color(0xFFEF6D62)
                      : const Color(0xFF4A5160),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              _timeLabel,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            Text(
              _isRecording ? 'Recording...' : 'Tap the mic to start recording',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF667085),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              height: 150,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFDDE4F2)),
              ),
              child: const Text(
                'Notes preview will appear here after recording.',
                style: TextStyle(color: Color(0xFF667085)),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('recordGenerateButton'),
                onPressed: _generate,
                child: const Text('Generate Note'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
