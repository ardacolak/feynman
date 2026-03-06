import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';
import 'package:ogrenme_ui_clone/screens/create/generate_result_screen.dart';

class PdfScreen extends StatefulWidget {
  const PdfScreen({super.key});

  @override
  State<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends State<PdfScreen> {
  String? _fileName;
  int? _pages;

  void _selectPdf() {
    setState(() {
      _fileName = 'biology_notes.pdf';
      _pages = 24;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF selected')),
    );
  }

  Future<void> _generate() async {
    if (_fileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a PDF first')),
      );
      return;
    }

    await ProgressTracker.addStudyMinutes(3, source: 'pdf_generate');
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GenerateResultScreen(
          source: 'PDF book or document',
          seedText: '$_fileName, $_pages pages',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF book or document')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              key: const Key('pdfSelectButton'),
              onTap: _selectPdf,
              borderRadius: BorderRadius.circular(16),
              child: Ink(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFFBF4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFCFEEDB)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.picture_as_pdf_rounded, size: 30),
                    SizedBox(width: 12),
                    Text(
                      'Choose PDF',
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
              _fileName ?? 'No PDF selected',
              style: const TextStyle(
                color: Color(0xFF667085),
                fontSize: 14,
              ),
            ),
            if (_pages != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Estimated pages: $_pages',
                  style: const TextStyle(
                    color: Color(0xFF667085),
                    fontSize: 13,
                  ),
                ),
              ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('pdfGenerateButton'),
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
