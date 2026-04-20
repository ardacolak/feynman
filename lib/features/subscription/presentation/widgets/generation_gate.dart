import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/screens/paywall_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/generation_access_service.dart';

Future<bool> ensureGenerationAccess(
  BuildContext context,
  GenerationInputType inputType,
) async {
  final decision =
      await GenerationAccessService.instance.evaluateGeneration(inputType);
  if (decision.allowed) return true;
  if (!context.mounted) return false;

  final shouldOpenPaywall = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(decision.title),
            content: Text(decision.message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(context.l10n.notNow),
              ),
              if (decision.shouldShowPaywall)
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(context.l10n.viewPremium),
                ),
            ],
          );
        },
      ) ??
      false;

  if (!shouldOpenPaywall || !context.mounted) return false;

  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const PaywallScreen()),
  );
  return false;
}
