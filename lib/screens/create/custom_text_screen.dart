import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';
import 'package:ogrenme_ui_clone/screens/create/generate_result_screen.dart';

class CustomTextScreen extends StatefulWidget {
  const CustomTextScreen({super.key});

  @override
  State<CustomTextScreen> createState() => _CustomTextScreenState();
}

class _CustomTextScreenState extends State<CustomTextScreen> {
  static const int _minLength = 20;
  final TextEditingController _controller = TextEditingController();
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _count = _controller.text.length);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final text = _controller.text.trim();
    if (text.length < _minLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter at least 20 characters'),
        ),
      );
      return;
    }

    await ProgressTracker.addStudyMinutes(3, source: 'custom_text_generate');
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GenerateResultScreen(
          source: 'Custom text',
          seedText: text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canGenerate = _controller.text.trim().length >= _minLength;
    return Scaffold(
      appBar: AppBar(title: const Text('Custom text')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: TextField(
                key: const Key('customTextField'),
                controller: _controller,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: 'Enter your custom text here...',
                  filled: true,
                  fillColor: const Color(0xFFF5FBF5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '$_count characters',
                style: const TextStyle(
                  color: Color(0xFF667085),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('customGenerateButton'),
                onPressed: canGenerate ? _generate : null,
                child: const Text('Generate Topic'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
