import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';

class ReviewSessionScreen extends StatelessWidget {
  final ReviewItem item;

  const ReviewSessionScreen({
    super.key,
    required this.item,
  });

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
              item.title,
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
                item.prompt,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2A3041),
                  height: 1.3,
                ),
              ),
            ),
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
      onPressed: () => Navigator.of(context).pop(rating),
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
