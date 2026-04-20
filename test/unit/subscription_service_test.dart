import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SubscriptionService', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SubscriptionService.instance.resetForTesting();
    });

    test('tracks selected offer and restore checkout activity', () async {
      final service = SubscriptionService.instance;

      await service.ensureInitialized();
      expect(service.snapshot.currentPlan, SubscriptionPlan.free);
      expect(service.snapshot.selectedOffer, SubscriptionPlan.yearly);

      await service.selectOffer(SubscriptionPlan.monthly);
      await service.recordCheckoutVisit();
      await service.recordRestoreRequest();

      final snapshot = service.snapshot;
      expect(snapshot.selectedOffer, SubscriptionPlan.monthly);
      expect(snapshot.checkoutVisitCount, 1);
      expect(snapshot.restoreRequestCount, 1);
      expect(snapshot.lastCheckoutVisitAt, isNotNull);
      expect(snapshot.lastRestoreRequestedAt, isNotNull);
      expect(snapshot.checkoutStatusLabel, contains('Last checkout visit'));
      expect(snapshot.restoreStatusLabel, contains('Last restore request'));
    });

    test('returns preview result when adapty key is missing', () async {
      final service = SubscriptionService.instance;

      await service.ensureInitialized();
      final result = await service.purchaseSelectedOffer();

      expect(result.status, SubscriptionActionStatus.previewOnly);
      expect(result.message, contains('ADAPTY_PUBLIC_SDK_KEY'));
    });
  });
}
