import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';

class ReviewSessionScreen extends StatefulWidget {
  final ReviewItem item;

  const ReviewSessionScreen({
    super.key,
    required this.item,
  });

  @override
  State<ReviewSessionScreen> createState() => _ReviewSessionScreenState();
}

class _ReviewSessionScreenState extends State<ReviewSessionScreen> {
  final DateTime _startedAt = DateTime.now();
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        title: const Text('Review Session'),
        backgroundColor: const Color(0xFFF6F6F8),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.item.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF161A28),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE8EAF1)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Text(
                widget.item.prompt,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2A3041),
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => setState(() => _showAnswer = !_showAnswer),
              icon: Icon(
                _showAnswer
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
              ),
              label: Text(_showAnswer ? 'Hide answer' : 'Show answer'),
            ),
            if (_showAnswer) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE8EAF1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Answer',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF5B6280),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.item.answer,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF252C3F),
                        height: 1.35,
                      ),
                    ),
                    if (widget.item.sourceLabel.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        widget.item.sourceLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6C7385),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: _rateButton(
                    context,
                    label: 'Again',
                    bg: const Color(0xFFFFE6E8),
                    text: const Color(0xFFC34A58),
                    rating: ReviewRating.again,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _rateButton(
                    context,
                    label: 'Good',
                    bg: const Color(0xFFEAF2FF),
                    text: const Color(0xFF3E5CB2),
                    rating: ReviewRating.good,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _rateButton(
                    context,
                    label: 'Easy',
                    bg: const Color(0xFFE7F7EE),
                    text: const Color(0xFF2C8C5A),
                    rating: ReviewRating.easy,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _rateButton(
    BuildContext context, {
    required String label,
    required Color bg,
    required Color text,
    required ReviewRating rating,
  }) {
    return ElevatedButton(
      onPressed: () => Navigator.of(context).pop(
        ReviewSessionOutcome(
          rating: rating,
          durationSeconds:
              DateTime.now().difference(_startedAt).inSeconds.clamp(10, 900),
        ),
      ),
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: bg,
        foregroundColor: text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 13),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}
