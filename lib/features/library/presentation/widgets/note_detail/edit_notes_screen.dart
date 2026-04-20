part of '../../screens/note_detail_screen.dart';

class _EditNotesScreen extends StatefulWidget {
  final String initialText;

  const _EditNotesScreen({
    required this.initialText,
  });

  @override
  State<_EditNotesScreen> createState() => _EditNotesScreenState();
}

class _EditNotesScreenState extends State<_EditNotesScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.editNotesAction)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(_controller.text.trim()),
                child: Text(context.l10n.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
