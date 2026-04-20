part of '../../screens/note_detail_screen.dart';

class _TranscriptScreen extends StatelessWidget {
  final String text;

  const _TranscriptScreen({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.transcriptFeature)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(
          text,
          style: const TextStyle(height: 1.5),
        ),
      ),
    );
  }
}
