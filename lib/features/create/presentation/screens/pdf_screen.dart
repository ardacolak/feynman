import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/application/generation_service.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_result_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/widgets/generation_gate.dart';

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
      SnackBar(content: Text(context.l10n.pdfSelected)),
    );
  }

  Future<void> _generate() async {
    if (_fileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.choosePdfFirst)),
      );
      return;
    }
    final allowed = await ensureGenerationAccess(
      context,
      GenerationInputType.pdf,
    );
    if (!allowed || !mounted) return;

    final result = await GenerationService.instance.generate(
      GenerationRequest(
        inputType: GenerationInputType.pdf,
        sourceLabel: context.l10n.pdfBookOrDocument,
        fileName: _fileName,
        pageCount: _pages,
      ),
    );
    await ProgressTracker.addStudyMinutes(3, source: 'pdf_generate');
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GenerateResultScreen(result: result),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.pdfBookOrDocument)),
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
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf_rounded, size: 30),
                    const SizedBox(width: 12),
                    Text(
                      context.l10n.choosePdf,
                      style: const TextStyle(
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
              _fileName ?? context.l10n.noPdfSelected,
              style: const TextStyle(
                color: Color(0xFF667085),
                fontSize: 14,
              ),
            ),
            if (_pages != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  context.l10n.estimatedPages(_pages!),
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
                child: Text(context.l10n.generateTopic),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
