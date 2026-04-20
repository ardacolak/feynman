import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/presentation/providers/ai_action_controller.dart';
import 'package:ogrenme_ui_clone/features/ai/presentation/widgets/ai_error_state.dart';
import 'package:ogrenme_ui_clone/features/ai/presentation/widgets/ai_loading_state.dart';

class AiActionSheet extends StatelessWidget {
  const AiActionSheet({
    super.key,
    required this.title,
    this.result,
    this.controller,
    this.primaryActionLabel,
    this.onPrimaryAction,
  });

  final String title;
  final AiResult? result;
  final AiActionController? controller;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final activeController = controller;
    final activeResult = result ?? activeController?.result;
    final failure = activeController?.failure;
    final isLoading = activeController?.isLoading ?? false;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD0D4DE),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            if (isLoading)
              const AiLoadingState()
            else if (failure != null)
              AiErrorState(failure: failure)
            else if (activeResult != null)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    activeResult.text,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF242833),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ),
                if (onPrimaryAction != null && primaryActionLabel != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: activeResult == null ? null : onPrimaryAction,
                      child: Text(primaryActionLabel!),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
