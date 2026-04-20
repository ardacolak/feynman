import 'package:flutter/material.dart';

class AiQuotaBanner extends StatelessWidget {
  const AiQuotaBanner({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8C47D)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFF795513),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
