import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/screens/paywall_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';

enum PremiumFeature {
  askAi,
  noteTranslation,
  generateQuiz,
  generateFlashcards,
  feynmanCoach,
}

Future<bool> ensurePremiumFeatureAccess(
  BuildContext context,
  PremiumFeature feature,
) async {
  if (PremiumAccessPolicy.unlocksAllFeatures) return true;
  await SubscriptionService.instance.ensureInitialized();
  if (SubscriptionService.instance.snapshot.hasPremium) return true;
  if (!context.mounted) return false;

  final label = _featureLabel(context, feature);
  final shouldOpenPaywall = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(context.l10n.premiumFeatureTitle(label)),
            content: Text(context.l10n.premiumFeatureMessage(label)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(context.l10n.notNow),
              ),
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

String _featureLabel(BuildContext context, PremiumFeature feature) {
  switch (feature) {
    case PremiumFeature.askAi:
      return context.l10n.askAiFeatureLabel;
    case PremiumFeature.noteTranslation:
      return context.l10n.translateFeatureLabel;
    case PremiumFeature.generateQuiz:
      return context.l10n.quizFeature;
    case PremiumFeature.generateFlashcards:
      return context.l10n.flashcardsFeature;
    case PremiumFeature.feynmanCoach:
      return context.l10n.feynmanModeLabel;
  }
}
