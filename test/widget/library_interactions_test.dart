import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';

import '../support/test_utils.dart';

class _PushObserver extends NavigatorObserver {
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

  group('Library interactions', () {
    testWidgets('tapping a note pushes detail route', (tester) async {
      final observer = _PushObserver();
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
      });
      await tester.pumpWidget(
        MaterialApp(
          home: const LibraryScreen(),
          navigatorObservers: [observer],
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      final openCard =
          tester.widget<InkWell>(find.byKey(const Key('libraryOpen0')));
      final pushBeforeTap = observer.pushCount;
      openCard.onTap?.call();
      await advance(tester, 520);

      expect(observer.pushCount, greaterThan(pushBeforeTap));
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('delete button removes note and undo restores it',
        (tester) async {
      await pumpRoute(tester, const LibraryScreen());

      expect(find.byIcon(Icons.delete_outline_rounded), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('libraryDelete0')));
      await advance(tester, 220);

      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
      expect(find.byType(SnackBarAction), findsOneWidget);

      final action = tester.widget<SnackBarAction>(find.byType(SnackBarAction));
      action.onPressed();
      await advance(tester, 220);

      expect(find.byIcon(Icons.delete_outline_rounded), findsNWidgets(2));
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}
