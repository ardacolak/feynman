import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/study_activity_service.dart';
import 'package:ogrenme_ui_clone/library/library_store.dart';
import 'package:ogrenme_ui_clone/library/quiz_service.dart';

class NoteQuizScreen extends StatefulWidget {
  final LibraryWork note;
  final QuizService? quizService;

  const NoteQuizScreen({
    super.key,
    required this.note,
    this.quizService,
  });

  @override
  State<NoteQuizScreen> createState() => _NoteQuizScreenState();
}

class _NoteQuizScreenState extends State<NoteQuizScreen> {
  final DateTime _startedAt = DateTime.now();
  bool _loading = true;
  String? _error;
  List<StudyQuizQuestion> _questions = const <StudyQuizQuestion>[];
  int _index = 0;
  int? _selectedIndex;
  int _score = 0;
  bool _submitted = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final questions = await (widget.quizService ?? QuizService.instance)
          .loadOrCreateForNote(widget.note);
      if (!mounted) return;
      setState(() {
        _questions = questions;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  void _selectAnswer(int optionIndex) {
    if (_submitted) return;
    final question = _questions[_index];
    setState(() {
      _selectedIndex = optionIndex;
      _submitted = true;
      if (optionIndex == question.correctIndex) {
        _score++;
      }
    });
  }

  Future<void> _advance() async {
    if (_index == _questions.length - 1) {
      await StudyActivityService.instance.logQuizCompleted(
        note: widget.note,
        score: _score,
        totalQuestions: _questions.length,
        durationSeconds:
            DateTime.now().difference(_startedAt).inSeconds.clamp(15, 3600),
      );
      if (!mounted) return;
      setState(() => _completed = true);
      return;
    }
    setState(() {
      _index++;
      _selectedIndex = null;
      _submitted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions.isEmpty ? null : _questions[_index];
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F8),
      appBar: AppBar(title: const Text('Quiz')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : _completed
                      ? _QuizCompletedState(
                          note: widget.note,
                          score: _score,
                          total: _questions.length,
                        )
                      : question == null
                          ? const Center(child: Text('No quiz questions yet.'))
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.note.title,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Question ${_index + 1} of ${_questions.length}',
                                  style: const TextStyle(
                                    color: Color(0xFF6C7385),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: const Color(0xFFDCE1EA),
                                    ),
                                  ),
                                  child: Text(
                                    question.prompt,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Expanded(
                                  child: ListView.separated(
                                    itemCount: question.options.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 10),
                                    itemBuilder: (context, optionIndex) {
                                      final option =
                                          question.options[optionIndex];
                                      final isCorrect =
                                          optionIndex == question.correctIndex;
                                      final isSelected =
                                          optionIndex == _selectedIndex;
                                      final backgroundColor = !_submitted
                                          ? Colors.white
                                          : isCorrect
                                              ? const Color(0xFFDFF5D8)
                                              : isSelected
                                                  ? const Color(0xFFF8D8D8)
                                                  : Colors.white;
                                      final borderColor = !_submitted
                                          ? const Color(0xFFD7DCE6)
                                          : isCorrect
                                              ? const Color(0xFF6FB25A)
                                              : isSelected
                                                  ? const Color(0xFFD86E6E)
                                                  : const Color(0xFFD7DCE6);
                                      return Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () =>
                                              _selectAnswer(optionIndex),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          child: Ink(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: backgroundColor,
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                              border: Border.all(
                                                color: borderColor,
                                                width: 1.4,
                                              ),
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  width: 28,
                                                  height: 28,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFF1F3F8),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            14),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    String.fromCharCode(
                                                      65 + optionIndex,
                                                    ),
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Text(
                                                    option,
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      height: 1.35,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                if (_submitted) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: const Color(0xFFDCE1EA),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedIndex ==
                                                  question.correctIndex
                                              ? 'Correct'
                                              : 'Review',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: _selectedIndex ==
                                                    question.correctIndex
                                                ? const Color(0xFF3E8C2C)
                                                : const Color(0xFFC05555),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          question.explanation,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            height: 1.45,
                                            color: Color(0xFF4A5264),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          question.sourceSnippet,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            height: 1.4,
                                            color: Color(0xFF6D7487),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed:
                                        _submitted ? () => _advance() : null,
                                    child: Text(
                                      _index == _questions.length - 1
                                          ? 'Finish'
                                          : 'Next question',
                                    ),
                                  ),
                                ),
                              ],
                            ),
        ),
      ),
    );
  }
}

class _QuizCompletedState extends StatelessWidget {
  final LibraryWork note;
  final int score;
  final int total;

  const _QuizCompletedState({
    required this.note,
    required this.score,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total == 0 ? 0 : ((score / total) * 100).round();
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFDCE1EA)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              size: 48,
              color: Color(0xFFF0B84B),
            ),
            const SizedBox(height: 12),
            Text(
              '$score / $total',
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$percentage% correct on ${note.title}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4B5263),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This score is based on locally generated quiz questions from your saved note.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: Color(0xFF6A7284),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
