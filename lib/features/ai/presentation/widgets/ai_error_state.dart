import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';

class AiErrorState extends StatelessWidget {
  const AiErrorState({
    super.key,
    required this.failure,
    this.onRetry,
  });

  final AiFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF4C5C8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            failure.userMessage,
            style: const TextStyle(
              color: Color(0xFF8C2D35),
              fontWeight: FontWeight.w700,
            ),
          ),
          if (onRetry != null && failure.retryable) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}
