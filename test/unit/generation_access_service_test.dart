import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/generation_access_service.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GenerationAccessService', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SubscriptionService.instance.resetForTesting();
      await GenerationAccessService.instance.resetForTesting();
    });

    test('unlocked build allows all generation modes without counting quota',
        () async {
      if (PremiumAccessPolicy.locksEnabled) return;

      final service = GenerationAccessService.instance;

      await service.ensureInitialized();
      expect(service.snapshot.hasUnlimitedAccess, isTrue);

      final text = await service.evaluateGeneration(GenerationInputType.text);
      final pdf = await service.evaluateGeneration(GenerationInputType.pdf);
      final youtube =
          await service.evaluateGeneration(GenerationInputType.youtube);

      expect(text.allowed, isTrue);
      expect(pdf.allowed, isTrue);
      expect(youtube.allowed, isTrue);

      await service.recordSuccessfulGeneration(GenerationInputType.text);
      await service.recordSuccessfulGeneration(
        GenerationInputType.capturedTextImage,
      );
      expect(service.snapshot.remainingFreeGenerations, 2);
    });

    test('locked free plan allows two text generations then blocks', () async {
      if (!PremiumAccessPolicy.locksEnabled) return;

      final service = GenerationAccessService.instance;

      await service.ensureInitialized();
      expect(service.snapshot.remainingFreeGenerations, 2);

      final first = await service.evaluateGeneration(GenerationInputType.text);
      expect(first.allowed, isTrue);

      await service.recordSuccessfulGeneration(GenerationInputType.text);
      expect(service.snapshot.remainingFreeGenerations, 1);

      await service.recordSuccessfulGeneration(
        GenerationInputType.capturedTextImage,
      );
      expect(service.snapshot.remainingFreeGenerations, 0);

      final blocked =
          await service.evaluateGeneration(GenerationInputType.text);
      expect(blocked.allowed, isFalse);
      expect(blocked.shouldShowPaywall, isTrue);
      expect(blocked.title, contains('Daily free limit'));
    });

    test('locked free plan blocks premium-only generation modes', () async {
      if (!PremiumAccessPolicy.locksEnabled) return;

      final decision = await GenerationAccessService.instance
          .evaluateGeneration(GenerationInputType.pdf);

      expect(decision.allowed, isFalse);
      expect(decision.shouldShowPaywall, isTrue);
      expect(decision.title, contains('Premium'));
    });

    test('locked premium plan unlocks advanced generation modes', () async {
      if (!PremiumAccessPolicy.locksEnabled) return;

      await SubscriptionService.instance.seedCurrentPlanForTesting(
        SubscriptionPlan.yearly,
      );

      final decision = await GenerationAccessService.instance
          .evaluateGeneration(GenerationInputType.youtube);

      expect(decision.allowed, isTrue);
      expect(GenerationAccessService.instance.snapshot.hasPremium, isTrue);
    });
  });
}
