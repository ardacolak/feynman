import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/screens/library/folder_picker_screen.dart';

class NoteDetailData {
  final String id;
  final String title;
  final DateTime createdAt;
  final String folderId;
  final String folderName;
  final String transcript;
  final String editableBody;

  const NoteDetailData({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.folderId,
    required this.folderName,
    required this.transcript,
    required this.editableBody,
  });

  NoteDetailData copyWith({
    String? folderId,
    String? folderName,
    String? editableBody,
  }) {
    return NoteDetailData(
      id: id,
      title: title,
      createdAt: createdAt,
      folderId: folderId ?? this.folderId,
      folderName: folderName ?? this.folderName,
      transcript: transcript,
      editableBody: editableBody ?? this.editableBody,
    );
  }
}

class NoteDetailScreen extends StatefulWidget {
  final NoteDetailData note;
  const NoteDetailScreen({super.key, required this.note});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late NoteDetailData _note;
  List<LibraryFolderOption> _folders = <LibraryFolderOption>[
    LibraryFolderOption.allNotes(),
  ];
  bool _feynmanMode = true;

  @override
  void initState() {
    super.initState();
    _note = widget.note;
    _loadFolders();
  }

  Future<void> _loadFolders() async {
    final loaded = await FolderPickerScreen.loadFolders();
    if (!mounted) return;
    setState(() => _folders = loaded);
  }

  String _formatDate(DateTime date) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = m[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$month $day, ${date.year} ${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  Future<void> _openAddToFolder() async {
    final counts = <String, int>{
      LibraryFolderOption.allNotesId:
          _note.folderId == LibraryFolderOption.allNotesId ? 1 : 0,
      for (final f in _folders.where((e) => !e.isDefault))
        f.id: _note.folderId == f.id ? 1 : 0,
    };

    final result = await Navigator.of(context).push<FolderPickerResult>(
      MaterialPageRoute(
        builder: (_) => FolderPickerScreen(
          initialFolders: _folders,
          selectedFolderId: _note.folderId,
          noteCounts: counts,
        ),
      ),
    );
    if (result == null || !mounted) return;
    final selected = result.folders.firstWhere(
      (e) => e.id == result.selectedFolderId,
      orElse: LibraryFolderOption.allNotes,
    );
    setState(() {
      _folders = result.folders;
      _note = _note.copyWith(folderId: selected.id, folderName: selected.name);
    });
  }

  Future<void> _openEdit() async {
    final updated = await Navigator.of(context).push<String>(
      MaterialPageRoute(
          builder: (_) => _EditNotesScreen(initialText: _note.editableBody)),
    );
    if (updated == null || !mounted) return;
    setState(() => _note = _note.copyWith(editableBody: updated));
  }

  void _openAskAi() => _showAskAiSheet(context);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5F8),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: _DetailBody(
                    note: _note,
                    dateText: _formatDate(_note.createdAt),
                    onBack: () => Navigator.of(context).pop(),
                    onMore: () =>
                        _openSimple(context, 'More', 'More actions soon'),
                    onAddTo: _openAddToFolder,
                    onFlashcards: () =>
                        _openSimple(context, 'Flashcards', 'Flashcards opened'),
                    onQuiz: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const _QuizScreen())),
                    onMindMap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const _MindMapScreen())),
                    onTranscript: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) =>
                                _TranscriptScreen(text: _note.transcript))),
                    onTranslate: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => _TranslateScreen(
                                sourceText: _note.editableBody))),
                    onEdit: _openEdit,
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: _BottomModes(
                  feynmanMode: _feynmanMode,
                  onAskAi: () {
                    setState(() => _feynmanMode = false);
                    _openAskAi();
                  },
                  onFeynman: () => setState(() => _feynmanMode = true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _openSimple(BuildContext context, String title, String message) {
  Navigator.of(context).push(
    MaterialPageRoute(
        builder: (_) => _SimplePage(title: title, message: message)),
  );
}

class _DetailBody extends StatelessWidget {
  final NoteDetailData note;
  final String dateText;
  final VoidCallback onBack;
  final VoidCallback onMore;
  final VoidCallback onAddTo;
  final VoidCallback onFlashcards;
  final VoidCallback onQuiz;
  final VoidCallback onMindMap;
  final VoidCallback onTranscript;
  final VoidCallback onTranslate;
  final VoidCallback onEdit;

  const _DetailBody({
    required this.note,
    required this.dateText,
    required this.onBack,
    required this.onMore,
    required this.onAddTo,
    required this.onFlashcards,
    required this.onQuiz,
    required this.onMindMap,
    required this.onTranscript,
    required this.onTranslate,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
                onPressed: onBack, icon: const Icon(Icons.arrow_back_rounded)),
            const Spacer(),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: const Color(0xFFECEEF7),
                  borderRadius: BorderRadius.circular(17)),
              alignment: Alignment.center,
              child: const Text('\u{1F914}', style: TextStyle(fontSize: 18)),
            ),
            const Spacer(),
            IconButton(
                onPressed: onMore, icon: const Icon(Icons.more_horiz_rounded)),
          ],
        ),
        Text(
          note.title,
          key: const Key('noteDetailTitle'),
          style: const TextStyle(
              fontSize: 24, height: 1.15, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(dateText,
                  style: const TextStyle(
                      color: Color(0xFF7D8495),
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ),
            InkWell(
              key: const Key('noteDetailAddToButton'),
              onTap: onAddTo,
              child: Row(
                children: [
                  const Icon(Icons.folder_rounded,
                      size: 16, color: Color(0xFF8A90EA)),
                  const SizedBox(width: 4),
                  Text('Add to (${note.folderName})',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700)),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SectionActions(title: 'Memory Practice', children: [
          _ActionCard(
            key: const Key('noteActionFlashcards'),
            title: 'Flashcards',
            icon: Icons.style_rounded,
            color: const Color(0xFFBEEBFA),
            onTap: onFlashcards,
          ),
          _ActionCard(
            key: const Key('noteActionQuiz'),
            title: 'Quiz',
            icon: Icons.quiz_outlined,
            color: const Color(0xFFF7BFD2),
            onTap: onQuiz,
          ),
        ]),
        const SizedBox(height: 10),
        _SectionActions(title: 'Visual', children: [
          _ActionCard(
            key: const Key('noteActionMindMap'),
            title: 'Mind Map',
            icon: Icons.account_tree_outlined,
            color: const Color(0xFFF8E9B2),
            onTap: onMindMap,
          ),
          _ActionCard(
            key: const Key('noteActionTranscript'),
            title: 'Transcript',
            icon: Icons.description_outlined,
            color: const Color(0xFFF7E2A5),
            onTap: onTranscript,
          ),
        ]),
        const SizedBox(height: 10),
        _SectionActions(title: 'Actions', children: [
          _ActionCard(
            key: const Key('noteActionTranslate'),
            title: 'Translate',
            icon: Icons.translate_rounded,
            color: const Color(0xFFE5DDFB),
            onTap: onTranslate,
          ),
          _ActionCard(
            key: const Key('noteActionEdit'),
            title: 'Edit notes',
            icon: Icons.edit_note_rounded,
            color: const Color(0xFFE9E3FB),
            onTap: onEdit,
          ),
        ]),
        const SizedBox(height: 14),
        const Text('Smart Notes',
            key: Key('noteSmartNotesSection'),
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Text(note.title,
            style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF42C8E6))),
        const SizedBox(height: 8),
        Text(note.editableBody,
            style: const TextStyle(
                fontSize: 14, height: 1.5, color: Color(0xFF242833))),
        const SizedBox(height: 12),
        const Text('Key Features',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF42C8E6))),
        const SizedBox(height: 8),
        _SmartTable(
          headers: const ['Feature', 'Description'],
          rows: const [
            [
              'Learn with the Feynman Technique',
              'Explain concepts simply to improve retention and understanding.'
            ],
            [
              'Automatic Summaries',
              'Summarize lectures, meetings and PDFs into study-ready notes.'
            ],
            [
              'Mind Mapping',
              'Visualize relationships between ideas and make review easier.'
            ],
            [
              'Chatbot Assistance',
              'Ask questions and get contextual explanations instantly.'
            ],
            [
              'Cross-Platform Access',
              'Sync notes across devices for anytime access.'
            ],
            [
              'Easy Sharing & Organization',
              'Share and organize notes into folders quickly.'
            ],
          ],
        ),
        const SizedBox(height: 12),
        const Text('Comparison with Other Apps',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF42C8E6))),
        const SizedBox(height: 8),
        _SmartTable(
          headers: const ['App Name', 'Key Features', 'Unique Selling Point'],
          rows: const [
            [
              'Feynman AI',
              'Feynman Technique, Mind Mapping',
              'AI-driven summaries + chatbot'
            ],
            [
              'Coconote',
              'Collaborative notes, cloud storage',
              'Team collaboration'
            ],
            [
              'Turbolearn AI',
              'Adaptive learning paths',
              'Personalized learning'
            ],
            ['Quizlet', 'Flashcards, games', 'Large user-generated library'],
          ],
        ),
        const SizedBox(height: 12),
        const Text('Conclusion',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF42C8E6))),
        const SizedBox(height: 4),
        const Text(
            'Feynman AI transforms complex materials into digestible notes for faster study and better recall.',
            style: TextStyle(fontSize: 14, height: 1.5)),
        const SizedBox(height: 12),
        const Text('Recommendation',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF42C8E6))),
        const SizedBox(height: 4),
        const Text(
            'Great for students and professionals who want structure, clarity, and retention in one workflow.',
            style: TextStyle(fontSize: 14, height: 1.5)),
        const SizedBox(height: 100),
      ],
    );
  }
}

class _SectionActions extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionActions({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: children[0]),
          const SizedBox(width: 8),
          Expanded(child: children[1])
        ]),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD4D9E4), width: 1.4),
          ),
          child: Row(children: [
            Icon(icon, size: 18, color: const Color(0xFF363E50)),
            const SizedBox(width: 8),
            Expanded(
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700))),
          ]),
        ),
      ),
    );
  }
}

class _SmartTable extends StatelessWidget {
  final List<String> headers;
  final List<List<String>> rows;
  const _SmartTable({required this.headers, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Table(
      border: TableBorder.all(color: const Color(0xFF9FA6B5), width: 1),
      defaultVerticalAlignment: TableCellVerticalAlignment.top,
      columnWidths: {
        for (int i = 0; i < headers.length; i++) i: const FlexColumnWidth(1)
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFFF3F4F8)),
          children: headers
              .map((h) => Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(h,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w800)),
                  ))
              .toList(),
        ),
        ...rows.map((r) => TableRow(
              children: r
                  .map((c) => Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(c,
                            style: const TextStyle(fontSize: 13, height: 1.45)),
                      ))
                  .toList(),
            )),
      ],
    );
  }
}

class _BottomModes extends StatelessWidget {
  final bool feynmanMode;
  final VoidCallback onAskAi;
  final VoidCallback onFeynman;
  const _BottomModes({
    required this.feynmanMode,
    required this.onAskAi,
    required this.onFeynman,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD8DCE6)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              key: const Key('noteBottomAskAi'),
              text: 'Ask AI',
              icon: Icons.auto_awesome_rounded,
              active: !feynmanMode,
              color: const Color(0xFFF5EEDB),
              onTap: onAskAi,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ModeButton(
              key: const Key('noteBottomFeynman'),
              text: 'Feynman',
              icon: Icons.psychology_alt_outlined,
              active: feynmanMode,
              color: const Color(0xFFD7F4CB),
              onTap: onFeynman,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool active;
  final Color color;
  final VoidCallback onTap;
  const _ModeButton({
    super.key,
    required this.text,
    required this.icon,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Ink(
        height: 42,
        decoration: BoxDecoration(
          color: active ? color : const Color(0xFFF6F7FA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFD9DDE7)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: const Color(0xFF3C4252)),
            const SizedBox(width: 8),
            Text(text,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _QuizScreen extends StatefulWidget {
  const _QuizScreen();

  @override
  State<_QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<_QuizScreen> {
  final _q = const [
    _Q('Core method of Feynman AI?',
        ['Pomodoro', 'Feynman Technique', 'Mindless review'], 1),
    _Q('Which feature is visual?', ['Mind Map', 'Transcript', 'Quiz'], 0),
    _Q('What helps digest long content?',
        ['Auto summaries', 'Wallpapers', 'Themes'], 0),
  ];
  int i = 0;
  int score = 0;
  int? pick;
  bool done = false;

  @override
  Widget build(BuildContext context) {
    if (done) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: Center(
            child: Text('Score: $score/${_q.length}',
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w800))),
      );
    }
    final q = _q[i];
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(q.question,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          for (int idx = 0; idx < q.options.length; idx++) ...[
            SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                    onPressed: pick == null
                        ? () {
                            setState(() {
                              pick = idx;
                              if (idx == q.answer) score++;
                            });
                          }
                        : null,
                    child: Text(q.options[idx]))),
            const SizedBox(height: 8),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: pick == null
                  ? null
                  : () {
                      if (i == _q.length - 1) {
                        setState(() => done = true);
                      } else {
                        setState(() {
                          i++;
                          pick = null;
                        });
                      }
                    },
              child: Text(i == _q.length - 1 ? 'Finish' : 'Next'),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Q {
  final String question;
  final List<String> options;
  final int answer;
  const _Q(this.question, this.options, this.answer);
}

class _MindMapScreen extends StatelessWidget {
  const _MindMapScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mind Map')),
      body: Center(
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: const [
            _Node('Feynman AI'),
            _Node('Summaries'),
            _Node('Mind Map'),
            _Node('Quiz'),
            _Node('Ask AI'),
          ],
        ),
      ),
    );
  }
}

class _Node extends StatelessWidget {
  final String text;
  const _Node(this.text);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xFFF6EEC7),
          borderRadius: BorderRadius.circular(12)),
      child: Text(text),
    );
  }
}

class _TranscriptScreen extends StatelessWidget {
  final String text;
  const _TranscriptScreen({required this.text});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('Transcript')),
        body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Text(text, style: const TextStyle(height: 1.5))));
  }
}

class _TranslateScreen extends StatefulWidget {
  final String sourceText;
  const _TranslateScreen({required this.sourceText});
  @override
  State<_TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends State<_TranslateScreen> {
  static const langs = ['Spanish', 'German', 'French', 'Turkish'];
  String selected = langs.first;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Translate')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              initialValue: selected,
              items: langs
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => selected = v ?? langs.first),
            ),
            const SizedBox(height: 12),
            Expanded(
                child: SingleChildScrollView(
                    child: Text(
                        '[Translated to $selected]\n\n${widget.sourceText}'))),
          ],
        ),
      ),
    );
  }
}

class _EditNotesScreen extends StatefulWidget {
  final String initialText;
  const _EditNotesScreen({required this.initialText});
  @override
  State<_EditNotesScreen> createState() => _EditNotesScreenState();
}

class _EditNotesScreenState extends State<_EditNotesScreen> {
  late final TextEditingController c;
  @override
  void initState() {
    super.initState();
    c = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit notes')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Expanded(
              child: TextField(
                  controller: c,
                  maxLines: null,
                  expands: true,
                  decoration:
                      const InputDecoration(border: OutlineInputBorder()))),
          const SizedBox(height: 10),
          SizedBox(
              width: double.infinity,
              child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(c.text.trim()),
                  child: const Text('Save'))),
        ]),
      ),
    );
  }
}

class _SimplePage extends StatelessWidget {
  final String title;
  final String message;
  const _SimplePage({required this.title, required this.message});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text(title)), body: Center(child: Text(message)));
  }
}

void _showAskAiSheet(BuildContext context) {
  final c = TextEditingController(text: 'Explain this note simply');
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
            color: Color(0xFFF7F8FC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Align(
              alignment: Alignment.centerLeft,
              child: Text('Ask AI',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
          const SizedBox(height: 8),
          TextField(
              controller: c,
              maxLines: 3,
              decoration: const InputDecoration(border: OutlineInputBorder())),
          const SizedBox(height: 10),
          SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                  onPressed: () => Navigator.of(ctx).pop(),
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Send'))),
        ]),
      ),
    ),
  );
}
