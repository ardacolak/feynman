import 'package:flutter/material.dart';

class AiDisabledBanner extends StatelessWidget {
  const AiDisabledBanner({
    super.key,
    this.message = 'AI features are disabled right now.',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF2F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4D9E6)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFF4E5668),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
