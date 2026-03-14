import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/screens/home_screen.dart';

import '../support/test_utils.dart';

class _TestNavigatorObserver extends NavigatorObserver {
  int pushCount = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushCount++;
    super.didPush(route, previousRoute);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
  });

  testWidgets('home profile header opens profile screen', (tester) async {
    final observer = _TestNavigatorObserver();
    await pumpRoute(
      tester,
      const HomeScreen(),
      navigatorObservers: [observer],
    );
    await advance(tester, 900);

    final profileHeader = find.byKey(const Key('profileHeaderButton'));
    final profileHeaderButton = tester.widget<InkWell>(profileHeader);
    final initialPushCount = observer.pushCount;
    profileHeaderButton.onTap?.call();
    await advance(tester, 200);

    expect(observer.pushCount, greaterThan(initialPushCount));
    expect(find.byKey(const Key('profileTab')), findsWidgets);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
