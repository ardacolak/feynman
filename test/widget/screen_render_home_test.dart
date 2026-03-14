import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/screens/home_screen.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/promo_cards.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

import '../support/test_utils.dart';

class _RecordingNavigatorObserver extends NavigatorObserver {
  final List<Route<dynamic>> pushedRoutes = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoutes.add(route);
    super.didPush(route, previousRoute);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
    await LocaleController.instance.setLanguage('en');
  });

  testWidgets('home screen renders core entry points', (tester) async {
    await pumpCloneApp(tester);

    expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);
    expect(find.byKey(const Key('createNotesCard')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });

  testWidgets('feynman start learning opens topic prompt screen',
      (tester) async {
    final observer = _RecordingNavigatorObserver();

    await pumpRoute(
      tester,
      const HomeScreen(),
      languageCode: 'en',
      navigatorObservers: [observer],
    );

    final startLearningButton =
        find.byKey(const Key('feynmanStartLearningCardButton'));

    expect(startLearningButton, findsOneWidget);

    await tester.ensureVisible(startLearningButton);
    tester.widget<CuteButton>(startLearningButton).onTap!.call();
    await tester.pump();
    await advance(tester, 600);

    expect(observer.pushedRoutes, hasLength(2));
    expect(find.byKey(const Key('feynmanPromptTopicInput')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
