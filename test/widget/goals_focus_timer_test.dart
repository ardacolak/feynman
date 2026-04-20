import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/l10n/app_localizations.dart';
import 'package:ogrenme_ui_clone/features/progress/application/focus_session_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/focus_session_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Future<void>.delayed(Duration.zero);
    await FocusSessionController.instance.resetForTesting();
    addTearDown(() async {
      await FocusSessionController.instance.resetForTesting();
    });
  });

  testWidgets('focus timer sheet starts from the provided countdown duration',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showFocusSessionSheet(context, initialMinutes: 20);
            });
            return const Scaffold(body: SizedBox.shrink());
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('focusTimerLabel')), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
  });
}
