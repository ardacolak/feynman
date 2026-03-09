import 'package:ogrenme_ui_clone/library/library_store.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';

class StudyFlashcard {
  final String id;
  final String noteId;
  final String prompt;
  final String answer;
  final String hint;
  final String sourceLabel;
  final String sourceSnippet;
  final int sortIndex;

  const StudyFlashcard({
    required this.id,
    required this.noteId,
    required this.prompt,
    required this.answer,
    required this.hint,
    required this.sourceLabel,
    required this.sourceSnippet,
    required this.sortIndex,
  });

  Map<String, Object?> toDatabaseMap() {
    return <String, Object?>{
      'id': id,
      'prompt': prompt,
      'answer': answer,
      'hint': hint,
      'sourceLabel': sourceLabel,
      'sourceSnippet': sourceSnippet,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }

  factory StudyFlashcard.fromRecord(StoredFlashcardRecord record) {
    return StudyFlashcard(
      id: record.id,
      noteId: record.noteId,
      prompt: record.prompt,
      answer: record.answer,
      hint: record.hint,
      sourceLabel: record.sourceLabel,
      sourceSnippet: record.sourceSnippet,
      sortIndex: record.sortIndex,
    );
  }
}

class FlashcardService {
  FlashcardService({
    StudyRepository? repository,
  }) : _repository = repository ?? StudyRepository.instance;

  static final FlashcardService instance = FlashcardService();

  final StudyRepository _repository;

  Future<List<StudyFlashcard>> loadOrCreateForNote(LibraryWork note) async {
    final existing = await _repository.loadFlashcardsForNote(note.id);
    if (existing.isNotEmpty) {
      return existing.map(StudyFlashcard.fromRecord).toList();
    }

    final generated = _generateFlashcards(note);
    await _repository.replaceFlashcardsForNote(
      noteId: note.id,
      flashcards: generated.map((card) => card.toDatabaseMap()).toList(),
    );
    return _repository
        .loadFlashcardsForNote(note.id)
        .then((records) => records.map(StudyFlashcard.fromRecord).toList());
  }

  List<StudyFlashcard> _generateFlashcards(LibraryWork note) {
    final seeds = <_FlashcardSeed>[];

    if (note.summary.trim().isNotEmpty) {
      seeds.add(
        _FlashcardSeed(
          prompt: 'How would you summarize ${note.title} in one sentence?',
          answer: note.summary.trim(),
          hint: _buildHint(note.summary),
          sourceLabel: note.source,
          sourceSnippet: note.summary.trim(),
        ),
      );
    }

    for (final point in note.keyPoints) {
      final cleaned = point.trim();
      if (cleaned.isEmpty) continue;
      seeds.add(
        _FlashcardSeed(
          prompt: 'What is a key idea from ${note.title}?',
          answer: cleaned,
          hint: _buildHint(cleaned),
          sourceLabel: note.source,
          sourceSnippet: cleaned,
        ),
      );
    }

    for (final citation in note.citations.take(2)) {
      final snippet = citation.snippet.trim();
      if (snippet.isEmpty) continue;
      seeds.add(
        _FlashcardSeed(
          prompt: 'Which source detail supports ${note.title}?',
          answer: snippet,
          hint: _buildHint(snippet),
          sourceLabel:
              citation.label.trim().isEmpty ? note.source : citation.label,
          sourceSnippet: snippet,
        ),
      );
    }

    if (seeds.isEmpty) {
      final fallbackFacts = note.editableBody
          .split(RegExp(r'[\n\.]'))
          .map((item) => item.trim())
          .where((item) => item.length > 24)
          .take(4);
      for (final fact in fallbackFacts) {
        seeds.add(
          _FlashcardSeed(
            prompt: 'What should you remember from ${note.title}?',
            answer: fact,
            hint: _buildHint(fact),
            sourceLabel: note.source,
            sourceSnippet: fact,
          ),
        );
      }
    }

    final uniqueAnswers = <String>{};
    final cards = <StudyFlashcard>[];
    for (final seed in seeds) {
      final normalized =
          seed.answer.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      if (normalized.isEmpty || !uniqueAnswers.add(normalized)) {
        continue;
      }
      cards.add(
        StudyFlashcard(
          id: 'flashcard_${note.id}_${cards.length}',
          noteId: note.id,
          prompt: seed.prompt,
          answer: seed.answer,
          hint: seed.hint,
          sourceLabel: seed.sourceLabel,
          sourceSnippet: seed.sourceSnippet,
          sortIndex: cards.length,
        ),
      );
      if (cards.length == 6) break;
    }

    if (cards.isNotEmpty) return cards;

    return <StudyFlashcard>[
      StudyFlashcard(
        id: 'flashcard_${note.id}_0',
        noteId: note.id,
        prompt: 'What is the main takeaway from ${note.title}?',
        answer: note.editableBody.trim().isEmpty
            ? 'Review the source again and add a summary to generate stronger flashcards.'
            : note.editableBody.trim(),
        hint: 'Use the note body to explain the topic simply.',
        sourceLabel: note.source,
        sourceSnippet: note.editableBody.trim(),
        sortIndex: 0,
      ),
    ];
  }

  String _buildHint(String text) {
    final words = text
        .split(RegExp(r'\s+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .take(6)
        .toList();
    if (words.isEmpty) {
      return 'Explain the idea in simple language.';
    }
    return 'Starts with: ${words.join(' ')}${text.split(RegExp(r'\s+')).length > words.length ? '...' : ''}';
  }
}

class _FlashcardSeed {
  final String prompt;
  final String answer;
  final String hint;
  final String sourceLabel;
  final String sourceSnippet;

  const _FlashcardSeed({
    required this.prompt,
    required this.answer,
    required this.hint,
    required this.sourceLabel,
    required this.sourceSnippet,
  });
}
