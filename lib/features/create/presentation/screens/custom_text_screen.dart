import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/application/generation_service.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_result_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/generation_access_service.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/widgets/generation_gate.dart';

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
        SnackBar(
          content: Text(
            context.l10n.atLeastCharactersError(_minLength, text.length),
          ),
        ),
      );
      return;
    }
    final allowed = await ensureGenerationAccess(
      context,
      GenerationInputType.text,
    );
    if (!allowed || !mounted) return;

    final result = await GenerationService.instance.generate(
      GenerationRequest(
        inputType: GenerationInputType.text,
        sourceLabel: context.l10n.customText,
        outputLanguage: 'auto',
        text: text,
      ),
    );
    await GenerationAccessService.instance.recordSuccessfulGeneration(
      GenerationInputType.text,
    );
    await ProgressTracker.addStudyMinutes(3, source: 'custom_text_generate');
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GenerateResultScreen(result: result),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canGenerate = _controller.text.trim().length >= _minLength;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.customText)),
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
                  hintText: context.l10n.typeOrPasteTextHere,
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
                context.l10n.characterCount(_count),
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
                child: Text(context.l10n.generateTopic),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
