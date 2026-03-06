import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';

class UploadAudioScreen extends StatefulWidget {
  const UploadAudioScreen({super.key});

  @override
  State<UploadAudioScreen> createState() => _UploadAudioScreenState();
}

class _UploadAudioScreenState extends State<UploadAudioScreen> {
  static const languages = [
    'Auto detect',
    'English',
    'Turkish',
    'Spanish',
    'German',
    'French',
    'Italian',
    'Portuguese',
    'Chinese',
    'Japanese',
    'Korean',
    'Arabic',
    'Russian',
  ];

  final AudioPlayer _player = AudioPlayer();
  PlatformFile? _audioFile;
  String _selectedLanguage = languages.first;
  bool _isUploading = false;
  bool _isGenerating = false;
  bool _isPlaying = false;
  Duration? _audioDuration;
  GeneratedTopic? _generatedTopic;

  @override
  void initState() {
    super.initState();
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _audioDuration = d);
    });
    _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _isPlaying = s == PlayerState.playing);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _pickAudio() async {
    if (_isUploading || _isGenerating) return;
    setState(() => _isUploading = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['mp3', 'wav', 'm4a', 'ogg', 'flac'],
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      if (file.path == null || file.path!.isEmpty) throw Exception();

      await _player.stop();
      await _player.setSourceDeviceFile(file.path!);
      final d = await _player.getDuration();

      if (!mounted) return;
      setState(() {
        _audioFile = file;
        _audioDuration = d;
        _generatedTopic = null;
      });
    } catch (_) {
      _snack('Audio upload failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _togglePreview() async {
    final path = _audioFile?.path;
    if (path == null || _isGenerating) return;
    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.resume();
    }
  }

  Future<void> _generate() async {
    if (_audioFile == null || _isGenerating) return;
    setState(() => _isGenerating = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      final lower = _audioFile!.name.toLowerCase();
      if (lower.contains('fail_upload')) {
        _snack('Audio upload failed. Please try again.');
        return;
      }

      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (lower.contains('fail_ai')) {
        _snack('Topic generation failed.');
        return;
      }

      final seed = _audioFile!.name.replaceAll(RegExp(r'\.[^.]+$'), '');
      final topic = GeneratedTopic.fromSeed(seed, _selectedLanguage);
      await ProgressTracker.addStudyMinutes(3, source: 'upload_audio_generate');

      if (!mounted) return;
      setState(() => _generatedTopic = topic);
    } catch (_) {
      _snack('Topic generation failed.');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _saveAsNote() async {
    final t = _generatedTopic;
    if (t == null) return;
    addGeneratedLibraryWork(title: t.title);
    _snack('Saved to Notes');
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LibraryScreen()),
    );
  }

  Future<void> _editNote() async {
    final t = _generatedTopic;
    if (t == null) return;
    final c = TextEditingController(text: t.title);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Note'),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(labelText: 'Topic title'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    c.dispose();
    if (updated != null && updated.isNotEmpty && mounted) {
      setState(() => _generatedTopic = t.copyWith(title: updated));
    }
  }

  void _flashcards() => _snack('Flashcards generated (preview)');
  void _cancelResult() => setState(() => _generatedTopic = null);
  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  String _fmt(Duration? d) {
    if (d == null) return '--:--';
    final m = (d.inSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0x25000000),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height * .9),
            decoration: const BoxDecoration(
              color: Color(0xFFF2F2F7),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                    width: 52,
                    height: 5,
                    decoration: BoxDecoration(
                        color: const Color(0xFFD2D5DE),
                        borderRadius: BorderRadius.circular(99))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 4, 8, 8),
                  child: Row(
                    children: [
                      IconButton(
                          onPressed: _isGenerating
                              ? null
                              : () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded)),
                      const Expanded(
                        child: Text('Generate from audio',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 31,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2D3138))),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                    children: [
                      AudioUploadCard(
                        file: _audioFile,
                        durationText: _fmt(_audioDuration),
                        isUploading: _isUploading,
                        isPlaying: _isPlaying,
                        onUploadTap: _pickAudio,
                        onPreviewTap: _togglePreview,
                      ),
                      const SizedBox(height: 16),
                      LanguageSelector(
                        value: _selectedLanguage,
                        options: languages,
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedLanguage = v);
                        },
                      ),
                      const SizedBox(height: 16),
                      GenerateTopicButton(
                        enabled: _audioFile != null && !_isGenerating,
                        loading: _isGenerating,
                        onTap: _generate,
                      ),
                      if (_isGenerating) ...[
                        const SizedBox(height: 10),
                        const _LoadingInfo(text: 'Analyzing audio...'),
                      ],
                      const SizedBox(height: 16),
                      if (_generatedTopic != null) ...[
                        TopicResultCard(topic: _generatedTopic!),
                        const SizedBox(height: 12),
                        _ResultActions(
                          onSave: _saveAsNote,
                          onEdit: _editNote,
                          onFlashcards: _flashcards,
                          onCancel: _cancelResult,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AudioUploadCard extends StatelessWidget {
  final PlatformFile? file;
  final String durationText;
  final bool isUploading;
  final bool isPlaying;
  final VoidCallback onUploadTap;
  final VoidCallback onPreviewTap;

  const AudioUploadCard({
    super.key,
    required this.file,
    required this.durationText,
    required this.isUploading,
    required this.isPlaying,
    required this.onUploadTap,
    required this.onPreviewTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('uploadAudioSelect'),
      onTap: isUploading ? null : onUploadTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: _cardDeco(),
        child: file == null
            ? Column(
                children: [
                  const Icon(Icons.audio_file_outlined,
                      size: 34, color: Color(0xFF4D525F)),
                  const SizedBox(height: 8),
                  Text(isUploading ? 'Uploading...' : 'Press to upload audio',
                      style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF343942))),
                  const SizedBox(height: 6),
                  const Text('(Supported formats: mp3, wav, m4a, ogg, flac)',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Color(0xFF6D7280))),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Audio uploaded',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1F2533))),
                  const SizedBox(height: 6),
                  Text('File: ${file!.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF555D6E))),
                  const SizedBox(height: 2),
                  Text('Duration: $durationText',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF555D6E))),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: onPreviewTap,
                    icon: Icon(isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded),
                    label: const Text('Preview'),
                  ),
                ],
              ),
      ),
    );
  }

  BoxDecoration _cardDeco() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E3138), width: 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0xFF4A4E56),
              offset: Offset(0, 8),
              blurRadius: 0,
              spreadRadius: -3)
        ],
      );
}

class LanguageSelector extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  const LanguageSelector(
      {super.key,
      required this.value,
      required this.options,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Icon(Icons.translate_rounded, size: 20),
        SizedBox(width: 8),
        Text('Topic generate language',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      ]),
      const SizedBox(height: 10),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2E3138), width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0xFF4A4E56),
                offset: Offset(0, 8),
                blurRadius: 0,
                spreadRadius: -3)
          ],
        ),
        child: DropdownButtonFormField<String>(
          key: const Key('uploadAudioLanguageDropdown'),
          initialValue: value,
          isExpanded: true,
          decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
          items: options
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    ]);
  }
}

class GenerateTopicButton extends StatelessWidget {
  final bool enabled;
  final bool loading;
  final VoidCallback onTap;
  const GenerateTopicButton(
      {super.key,
      required this.enabled,
      required this.loading,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        key: const Key('uploadGenerateButton'),
        onPressed: enabled ? onTap : null,
        icon: loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.auto_awesome_rounded, size: 18),
        label: Text(loading ? 'Analyzing audio...' : 'Generate Topic'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF9498A3),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFAFB2BC),
          disabledForegroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

class TopicResultCard extends StatelessWidget {
  final GeneratedTopic topic;
  const TopicResultCard({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('topicResultCard'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDDE2EC))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Topic',
            style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6A7182),
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('"${topic.title}"',
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E2433))),
        const SizedBox(height: 12),
        const Text('Summary',
            style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6A7182),
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(topic.summary,
            style: const TextStyle(
                fontSize: 15, height: 1.35, color: Color(0xFF2D3446))),
        const SizedBox(height: 12),
        const Text('Key points',
            style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6A7182),
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        for (final p in topic.keyPoints)
          Text('- $p',
              style: const TextStyle(
                  fontSize: 15, height: 1.35, color: Color(0xFF2D3446))),
      ]),
    );
  }
}

class _ResultActions extends StatelessWidget {
  final VoidCallback onSave;
  final VoidCallback onEdit;
  final VoidCallback onFlashcards;
  final VoidCallback onCancel;
  const _ResultActions(
      {required this.onSave,
      required this.onEdit,
      required this.onFlashcards,
      required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 10, runSpacing: 10, children: [
      _btn(context, 'Save as Note', onSave, filled: true),
      _btn(context, 'Edit Note', onEdit),
      _btn(context, 'Generate Flashcards', onFlashcards),
      _btn(context, 'Cancel', onCancel),
    ]);
  }

  Widget _btn(BuildContext context, String label, VoidCallback onTap,
      {bool filled = false}) {
    final w = (MediaQuery.of(context).size.width - 14 * 2 - 10 - 12) / 2;
    return SizedBox(
      width: w,
      child: filled
          ? ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46)),
              child: Text(label, textAlign: TextAlign.center))
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46)),
              child: Text(label, textAlign: TextAlign.center)),
    );
  }
}

class _LoadingInfo extends StatelessWidget {
  final String text;
  const _LoadingInfo({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
          color: const Color(0xFFEAF1FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD2DEFA))),
      child: Row(children: [
        const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2)),
        const SizedBox(width: 10),
        Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: Color(0xFF2D3854))),
      ]),
    );
  }
}

class GeneratedTopic {
  final String title;
  final String summary;
  final List<String> keyPoints;
  const GeneratedTopic(
      {required this.title, required this.summary, required this.keyPoints});

  factory GeneratedTopic.fromSeed(String seed, String language) {
    final cleaned = seed.replaceAll(RegExp(r'[_-]+'), ' ').trim();
    final title = cleaned.isEmpty ? 'Machine Learning Basics' : _title(cleaned);
    final lang = language == 'Auto detect' ? 'Auto-detected' : language;
    return GeneratedTopic(
      title: title,
      summary:
          'This audio was analyzed in $lang mode and summarizes the fundamentals of the topic with practical examples.',
      keyPoints: const [
        'Training data',
        'Model prediction',
        'Feature extraction'
      ],
    );
  }

  GeneratedTopic copyWith(
      {String? title, String? summary, List<String>? keyPoints}) {
    return GeneratedTopic(
        title: title ?? this.title,
        summary: summary ?? this.summary,
        keyPoints: keyPoints ?? this.keyPoints);
  }

  static String _title(String v) => v
      .split(' ')
      .where((e) => e.isNotEmpty)
      .map((e) => '${e[0].toUpperCase()}${e.substring(1).toLowerCase()}')
      .join(' ');
}
