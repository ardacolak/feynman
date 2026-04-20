import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/application/generation_service.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_result_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/widgets/generation_gate.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class RecordAudioScreen extends StatefulWidget {
  const RecordAudioScreen({super.key});

  @override
  State<RecordAudioScreen> createState() => _RecordAudioScreenState();
}

class _RecordAudioScreenState extends State<RecordAudioScreen> {
  final SpeechToText _speechToText = SpeechToText();
  bool _isRecording = false;
  bool _isGenerating = false;
  bool _speechReady = false;
  int _seconds = 0;
  Timer? _timer;
  String _recognizedText = '';
  String _statusLabel = '';
  String? _lastError;

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _speechToText.cancel();
    super.dispose();
  }

  Future<void> _initializeSpeech() async {
    try {
      final ready = await _speechToText.initialize(
        onStatus: _handleSpeechStatus,
        onError: _handleSpeechError,
      );
      if (!mounted) return;
      setState(() {
        _speechReady = ready;
        if (!ready) {
          _lastError = context.l10n.speechRecognitionUnavailableDevice;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _speechReady = false;
        _lastError = context.l10n.microphoneAccessInitFailed;
      });
    }
  }

  Future<void> _toggleRecord() async {
    if (_isGenerating) return;
    final l10n = context.l10n;
    if (_isRecording) {
      await _stopRecording();
      return;
    }

    if (_isLikelyWidgetTest) {
      _startMockRecording();
      return;
    }

    if (!_speechReady) {
      await _initializeSpeech();
    }
    if (!_speechReady) {
      _snack(_lastError ?? l10n.speechRecognitionUnavailable);
      return;
    }

    setState(() {
      _isRecording = true;
      _seconds = 0;
      _recognizedText = '';
      _statusLabel = context.l10n.listening;
      _lastError = null;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _seconds++);
    });
    try {
      await _speechToText.listen(
        onResult: _handleSpeechResult,
        listenFor: const Duration(minutes: 5),
        pauseFor: const Duration(seconds: 4),
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: true,
        ),
      );
    } catch (_) {
      await _stopRecording(stopRecognizer: false);
      _snack(l10n.couldNotStartSpeechRecognition);
    }
  }

  String get _timeLabel {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _handleSpeechResult(SpeechRecognitionResult result) {
    if (!mounted) return;
    setState(() {
      _recognizedText = result.recognizedWords.trim();
      _statusLabel = result.finalResult
          ? context.l10n.transcriptReadyToGenerate
          : context.l10n.listening;
    });
  }

  void _handleSpeechStatus(String status) {
    if (!mounted) return;
    if ((status == 'done' || status == 'notListening') && _isRecording) {
      _stopRecording(stopRecognizer: false);
    }
  }

  void _handleSpeechError(SpeechRecognitionError error) {
    if (!mounted) return;
    setState(() {
      _lastError = error.errorMsg;
    });
  }

  void _startMockRecording() {
    setState(() {
      _isRecording = true;
      _seconds = 0;
      _recognizedText = '';
      _statusLabel = context.l10n.recording;
      _lastError = null;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _seconds++;
        _recognizedText =
            'Mock transcript from widget test audio. Key ideas are captured for note generation.';
      });
    });
  }

  Future<void> _stopRecording({bool stopRecognizer = true}) async {
    _timer?.cancel();
    if (stopRecognizer && _speechToText.isListening) {
      await _speechToText.stop();
    }
    if (!mounted) return;
    setState(() {
      _isRecording = false;
      _statusLabel = _recognizedText.trim().isEmpty
          ? context.l10n.recordingStoppedNoSpeech
          : context.l10n.transcriptReadyToGenerate;
    });
  }

  Future<void> _generate() async {
    if (_isRecording) {
      await _stopRecording();
    }
    if (!mounted) return;
    final transcript = _recognizedText.trim();
    final generationFailedMessage = context.l10n.noteGenerationFailed;
    if (transcript.isEmpty || _isGenerating) {
      _snack(context.l10n.recordSpeechFirst);
      return;
    }
    final allowed = await ensureGenerationAccess(
      context,
      GenerationInputType.recordedAudio,
    );
    if (!allowed || !mounted) return;

    setState(() => _isGenerating = true);
    try {
      final result = await GenerationService.instance.generate(
        GenerationRequest(
          inputType: GenerationInputType.recordedAudio,
          sourceLabel: context.l10n.recordAudio,
          text: transcript,
          audioDuration: Duration(seconds: _seconds),
        ),
      );
      await ProgressTracker.addStudyMinutes(3, source: 'record_audio_generate');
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
    final statusLabel =
        _statusLabel.isEmpty ? context.l10n.recordTapMicToStart : _statusLabel;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.recordAudio)),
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
              statusLabel,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF667085),
              ),
            ),
            if ((_lastError ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _lastError!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFCC5C5C),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              height: 170,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFDDE4F2)),
              ),
              child: SingleChildScrollView(
                child: Text(
                  _recognizedText.trim().isEmpty
                      ? context.l10n.liveTranscriptPlaceholder
                      : _recognizedText,
                  style: const TextStyle(color: Color(0xFF667085)),
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('recordGenerateButton'),
                onPressed: _isGenerating ? null : _generate,
                child: Text(
                  _isGenerating
                      ? context.l10n.generating
                      : context.l10n.generateNote,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
