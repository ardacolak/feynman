import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/privacy_policy_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/terms_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Legal screens', () {
    setUp(() async {
      await prepareTestPrefs();
    });

    testWidgets('privacy policy keeps english body and localized chrome',
        (tester) async {
      await pumpRoute(
        tester,
        const PrivacyPolicyScreen(),
        languageCode: 'tr',
      );

      expect(find.text('Gizlilik Politikası'), findsOneWidget);
      expect(
        find.text(
          'Bu hukuki metin şu anda yalnızca İngilizce olarak sunuluyor.',
        ),
        findsOneWidget,
      );
      expect(find.text('1. Information We Collect'), findsOneWidget);
      expect(find.text('Tarayıcıda aç'), findsOneWidget);
    });

    testWidgets('terms keeps english body and localized chrome',
        (tester) async {
      await pumpRoute(
        tester,
        const TermsScreen(),
        languageCode: 'tr',
      );

      expect(find.text('Hizmet Şartları'), findsOneWidget);
      expect(
        find.text(
          'Bu hukuki metin şu anda yalnızca İngilizce olarak sunuluyor.',
        ),
        findsOneWidget,
      );
      expect(find.text('1. Acceptance of Terms'), findsOneWidget);
      expect(find.text('Tarayıcıda aç'), findsOneWidget);
    });
  });
}
