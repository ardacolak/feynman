import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';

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
    setUp(() async {
      await prepareTestPrefs();
      await LibraryStore.instance.ensureInitialized();
    });

    testWidgets('tapping a note pushes detail route', (tester) async {
      final observer = _PushObserver();
      await pumpRoute(
        tester,
        const LibraryScreen(),
        navigatorObservers: [observer],
      );
      await advance(tester, 120);

      final openCard =
          tester.widget<InkWell>(find.byKey(const Key('libraryOpen0')));
      final pushBeforeTap = observer.pushCount;
      openCard.onTap?.call();
      await advance(tester, 520);

      expect(observer.pushCount, greaterThan(pushBeforeTap));
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('delete actions render for visible notes', (tester) async {
      await pumpRoute(tester, const LibraryScreen());
      expect(libraryWorksNotifier.value, isNotEmpty);
      expect(find.byKey(const Key('libraryDelete0')), findsOneWidget);
      if (libraryWorksNotifier.value.length > 1) {
        expect(find.byKey(const Key('libraryDelete1')), findsOneWidget);
      }
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('search filters the visible notes', (tester) async {
      await pumpRoute(tester, const LibraryScreen());
      final works = List.of(libraryWorksNotifier.value);
      expect(works, isNotEmpty);
      final primaryWork = works.first;
      final secondaryWork = works.length > 1 ? works[1] : null;

      final searchInput = find.byKey(const Key('librarySearchInput'));
      expect(searchInput, findsOneWidget);

      await tester.enterText(searchInput, primaryWork.title.toLowerCase());
      await advance(tester, 220);

      expect(find.text(primaryWork.title), findsOneWidget);
      if (secondaryWork != null) {
        expect(find.text(secondaryWork.title), findsNothing);
      }

      await tester.tap(find.byKey(const Key('librarySearchClear')));
      await advance(tester, 220);

      expect(find.text(primaryWork.title), findsOneWidget);
      if (secondaryWork != null) {
        expect(find.text(secondaryWork.title), findsOneWidget);
      }
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}
