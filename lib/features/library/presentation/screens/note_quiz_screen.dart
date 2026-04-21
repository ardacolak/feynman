import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/study_activity_service.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/application/quiz_service.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/study_review_ui.dart';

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
  List<int?> _selectedAnswers = const <int?>[];
  int _index = 0;
  int _score = 0;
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
      _debugLogLoadedQuestions(questions);
      if (!mounted) return;
      setState(() {
        _questions = questions;
        _selectedAnswers = List<int?>.filled(questions.length, null);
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

  void _debugLogLoadedQuestions(List<StudyQuizQuestion> questions) {
    assert(() {
      final uniquePrompts = questions
          .map((question) => question.prompt.trim().toLowerCase())
          .toSet()
          .length;
      final summary = questions
          .asMap()
          .entries
          .map((entry) => '[${entry.key}] ${entry.value.prompt}')
          .join(' || ');
      debugPrint(
        '[quiz.ui] note=${widget.note.id} count=${questions.length} '
        'unique=$uniquePrompts prompts=$summary',
      );
      return true;
    }());
  }

  StudyQuizQuestion? get _activeQuestion =>
      _questions.isEmpty ? null : _questions[_index];

  int? get _currentSelection =>
      _selectedAnswers.isEmpty ? null : _selectedAnswers[_index];

  bool get _currentSubmitted => _currentSelection != null;

  void _selectAnswer(int optionIndex) {
    if (_completed || _currentSubmitted || _questions.isEmpty) return;
    final question = _questions[_index];
    setState(() {
      _selectedAnswers[_index] = optionIndex;
      if (optionIndex == question.correctIndex) {
        _score++;
      }
    });
  }

  Future<void> _advance() async {
    if (!_currentSubmitted) return;
    if (_index == _questions.length - 1) {
      setState(() => _completed = true);
      unawaited(
        StudyActivityService.instance.logQuizCompleted(
          note: widget.note,
          score: _score,
          totalQuestions: _questions.length,
          durationSeconds:
              DateTime.now().difference(_startedAt).inSeconds.clamp(15, 3600),
        ),
      );
      return;
    }
    setState(() => _index++);
  }

  @override
  Widget build(BuildContext context) {
    final question = _activeQuestion;
    return Scaffold(
      backgroundColor: const Color(0xFFF3F1FB),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0EDFB),
              Color(0xFFF7F4EE),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            child: Column(
              children: [
                _QuizHero(
                  note: widget.note,
                  totalQuestions: _questions.length,
                  score: _score,
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Transform.translate(
                    offset: const Offset(0, -18),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(34),
                        border: Border.all(color: const Color(0xFFECE3DD)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x16000000),
                            blurRadius: 24,
                            offset: Offset(0, 14),
                            spreadRadius: -16,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                            child: StudyReviewMetricRow(
                              key: const Key('quizMetricRow'),
                              leadingLabel: context.l10n.studyQuestionsCount(
                                _questions.length,
                              ),
                              trailingLabel: context.l10n.studyCorrectCount(
                                _score,
                              ),
                              leadingActive: true,
                              trailingActive: _score > 0,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: _loading
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : _error != null
                                    ? Center(
                                        child: Padding(
                                          padding: const EdgeInsets.all(20),
                                          child: StudyStateSurface(
                                            icon: Icons.error_outline_rounded,
                                            tint: const Color(0xFFFFF0F1),
                                            iconColor: const Color(0xFFD45B69),
                                            title:
                                                context.l10n.quizLoadErrorTitle,
                                            message: _error!,
                                          ),
                                        ),
                                      )
                                    : _completed
                                        ? SingleChildScrollView(
                                            padding: const EdgeInsets.fromLTRB(
                                                20, 18, 20, 22),
                                            child: _QuizCompletedState(
                                              key: const Key(
                                                'quizCompletedSummary',
                                              ),
                                              note: widget.note,
                                              score: _score,
                                              total: _questions.length,
                                            ),
                                          )
                                        : question == null
                                            ? Center(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(20),
                                                  child: StudyStateSurface(
                                                    icon: Icons.quiz_outlined,
                                                    tint: const Color(
                                                      0xFFFFF6E5,
                                                    ),
                                                    iconColor: const Color(
                                                      0xFFCC8B34,
                                                    ),
                                                    title: context
                                                        .l10n.quizEmptyTitle,
                                                    message: context
                                                        .l10n.quizEmptyMessage,
                                                  ),
                                                ),
                                              )
                                            : ListView(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        20, 14, 20, 22),
                                                children: [
                                                  for (int i = 0;
                                                      i < _index;
                                                      i++) ...[
                                                    _CompletedQuestionCard(
                                                      key: Key(
                                                        'quizCompletedCard_$i',
                                                      ),
                                                      question: _questions[i],
                                                      questionNumber: i + 1,
                                                      isCorrect:
                                                          _selectedAnswers[i] ==
                                                              _questions[i]
                                                                  .correctIndex,
                                                    ),
                                                    const SizedBox(height: 12),
                                                  ],
                                                  _ActiveQuestionCard(
                                                    key: const Key(
                                                      'quizActiveCard',
                                                    ),
                                                    question: question,
                                                    questionNumber: _index + 1,
                                                    totalQuestions:
                                                        _questions.length,
                                                    selectedIndex:
                                                        _currentSelection,
                                                    onSelectAnswer:
                                                        _selectAnswer,
                                                    onAdvance: _advance,
                                                  ),
                                                  const SizedBox(height: 12),
                                                  for (int i = _index + 1;
                                                      i < _questions.length;
                                                      i++) ...[
                                                    _PreviewQuestionCard(
                                                      key: Key(
                                                        'quizPreviewCard_$i',
                                                      ),
                                                      question: _questions[i],
                                                      questionNumber: i + 1,
                                                    ),
                                                    const SizedBox(height: 12),
                                                  ],
                                                ],
                                              ),
                          ),
                        ],
                      ),
                    ),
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

class _QuizHero extends StatelessWidget {
  final LibraryWork note;
  final int totalQuestions;
  final int score;

  const _QuizHero({
    required this.note,
    required this.totalQuestions,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return StudyReviewHeroShell(
      key: const Key('quizHero'),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF6A60F2),
          Color(0xFF9C8AF8),
          Color(0xFFF4BB8C),
        ],
        stops: [0.0, 0.55, 1.0],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StudyReviewIconButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  note.source,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.86),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              StudyReviewBadge(
                label: studyReviewMonogram(note.title),
                size: 72,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            note.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.04,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.quizHeroSubtitle(totalQuestions, score),
            style: TextStyle(
              color: Colors.white.withOpacity(0.84),
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletedQuestionCard extends StatelessWidget {
  final StudyQuizQuestion question;
  final int questionNumber;
  final bool isCorrect;

  const _CompletedQuestionCard({
    super.key,
    required this.question,
    required this.questionNumber,
    required this.isCorrect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF0E6DD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StudyReviewChip(
                label: context.l10n.studyQuestionNumber(questionNumber),
                backgroundColor: const Color(0xFFF1ECFF),
                textColor: const Color(0xFF7158D8),
              ),
              StudyReviewChip(
                label: context.l10n.studyCompletedStatus,
                backgroundColor: const Color(0xFFEFF2F8),
                textColor: const Color(0xFF667089),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            question.prompt,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1.28,
              color: Color(0xFF1F2433),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  question.sourceLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF82879A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              StudyReviewChip(
                label: isCorrect
                    ? context.l10n.studyCorrectStatus
                    : context.l10n.studyReviewStatus,
                backgroundColor: isCorrect
                    ? const Color(0xFFE7F6EC)
                    : const Color(0xFFFFF1F1),
                textColor: isCorrect
                    ? const Color(0xFF2E8A65)
                    : const Color(0xFFCA5F6C),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewQuestionCard extends StatelessWidget {
  final StudyQuizQuestion question;
  final int questionNumber;

  const _PreviewQuestionCard({
    super.key,
    required this.question,
    required this.questionNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFAFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE7E3F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StudyReviewChip(
                label: context.l10n.studyQuestionNumber(questionNumber),
                backgroundColor: const Color(0xFFF1ECFF),
                textColor: const Color(0xFF7158D8),
              ),
              StudyReviewChip(
                label: context.l10n.studyUpNextStatus,
                backgroundColor: const Color(0xFFFFF3DF),
                textColor: const Color(0xFFB57922),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            question.prompt,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              height: 1.32,
              color: Color(0xFF2B3040),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            question.sourceLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF868DA2),
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveQuestionCard extends StatelessWidget {
  final StudyQuizQuestion question;
  final int questionNumber;
  final int totalQuestions;
  final int? selectedIndex;
  final ValueChanged<int> onSelectAnswer;
  final Future<void> Function() onAdvance;

  const _ActiveQuestionCard({
    super.key,
    required this.question,
    required this.questionNumber,
    required this.totalQuestions,
    required this.selectedIndex,
    required this.onSelectAnswer,
    required this.onAdvance,
  });

  @override
  Widget build(BuildContext context) {
    final submitted = selectedIndex != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFDFA),
            Color(0xFFF8F3FF),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFEAE2DB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 10),
            spreadRadius: -14,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StudyReviewChip(
                label: question.sourceLabel,
                backgroundColor: const Color(0xFFE9F0FF),
                textColor: const Color(0xFF4864C0),
              ),
              StudyReviewChip(
                label: context.l10n.studyQuestionProgress(
                  questionNumber,
                  totalQuestions,
                ),
                backgroundColor: const Color(0xFFF2EDFF),
                textColor: const Color(0xFF775FE0),
              ),
              StudyReviewChip(
                label: context.l10n.studyCurrentStatus,
                backgroundColor: const Color(0xFFFFF0DF),
                textColor: const Color(0xFFB57922),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            question.prompt,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              height: 1.22,
              color: Color(0xFF1E2434),
              letterSpacing: -0.45,
            ),
          ),
          const SizedBox(height: 18),
          for (int optionIndex = 0;
              optionIndex < question.options.length;
              optionIndex++) ...[
            _QuizOptionTile(
              key: Key('quizOption_$optionIndex'),
              optionLabel: String.fromCharCode(65 + optionIndex),
              optionText: question.options[optionIndex],
              selected: selectedIndex == optionIndex,
              submitted: submitted,
              correct: optionIndex == question.correctIndex,
              onTap: () => onSelectAnswer(optionIndex),
            ),
            if (optionIndex != question.options.length - 1)
              const SizedBox(height: 10),
          ],
          if (submitted) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.88),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE7DED7)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selectedIndex == question.correctIndex
                        ? context.l10n.studyCorrectStatus
                        : context.l10n.studyReviewStatus,
                    style: TextStyle(
                      color: selectedIndex == question.correctIndex
                          ? const Color(0xFF2F8A65)
                          : const Color(0xFFCA5F6C),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    question.explanation,
                    style: const TextStyle(
                      color: Color(0xFF545D72),
                      fontSize: 14.2,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    question.sourceSnippet,
                    style: const TextStyle(
                      color: Color(0xFF81879A),
                      fontSize: 12.8,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: StudyDockButton(
                key: const Key('quizContinueButton'),
                label: questionNumber == totalQuestions
                    ? context.l10n.studyFinish
                    : context.l10n.studyContinue,
                icon: questionNumber == totalQuestions
                    ? Icons.flag_rounded
                    : Icons.arrow_forward_rounded,
                emphasized: true,
                onTap: onAdvance,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuizOptionTile extends StatelessWidget {
  final String optionLabel;
  final String optionText;
  final bool selected;
  final bool submitted;
  final bool correct;
  final VoidCallback onTap;

  const _QuizOptionTile({
    super.key,
    required this.optionLabel,
    required this.optionText,
    required this.selected,
    required this.submitted,
    required this.correct,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = !submitted
        ? Colors.white
        : correct
            ? const Color(0xFFE6F6EC)
            : selected
                ? const Color(0xFFFFF0F1)
                : Colors.white;
    final borderColor = !submitted
        ? const Color(0xFFE3DCD4)
        : correct
            ? const Color(0xFF71B989)
            : selected
                ? const Color(0xFFD86C78)
                : const Color(0xFFE3DCD4);
    final labelFill = submitted && correct
        ? const Color(0xFF2F8A65)
        : submitted && selected
            ? const Color(0xFFCA5F6C)
            : const Color(0xFFF2F3F7);
    final labelTextColor = submitted && (correct || selected)
        ? Colors.white
        : const Color(0xFF525B70);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: submitted ? null : onTap,
        child: Ink(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderColor, width: 1.4),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: labelFill,
                  borderRadius: BorderRadius.circular(17),
                ),
                alignment: Alignment.center,
                child: Text(
                  optionLabel,
                  style: TextStyle(
                    color: labelTextColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  optionText,
                  style: const TextStyle(
                    color: Color(0xFF2D3242),
                    fontSize: 15.5,
                    height: 1.38,
                    fontWeight: FontWeight.w600,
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
    super.key,
    required this.note,
    required this.score,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total == 0 ? 0 : ((score / total) * 100).round();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFDF9),
            Color(0xFFF6F1FF),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFEAE2DB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1CC),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: Color(0xFFC28A22),
              size: 34,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '$score / $total',
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: Color(0xFF202535),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.quizCompletionSummary(percentage, note.title),
            style: const TextStyle(
              fontSize: 17,
              height: 1.35,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4D556B),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              StudyReviewChip(
                label: context.l10n.studyQuestionsCount(total),
                backgroundColor: const Color(0xFFEAF0FF),
                textColor: const Color(0xFF4864C0),
              ),
              StudyReviewChip(
                label: context.l10n.studyCorrectCount(score),
                backgroundColor: const Color(0xFFE9F7EF),
                textColor: const Color(0xFF2F8A65),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.quizCompletionFootnote,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Color(0xFF70778C),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
