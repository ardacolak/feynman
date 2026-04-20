import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/progress/application/focus_session_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/focus_session_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Focus session', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Future<void>.delayed(Duration.zero);
      await FocusSessionController.instance.resetForTesting();
      addTearDown(() async {
        await FocusSessionController.instance.resetForTesting();
      });
    });

    testWidgets('pauses in background and resumes from remaining time',
        (tester) async {
      final controller = FocusSessionController.instance;
      await controller.ensureInitialized();
      await controller.startNewSession(durationMinutes: 1);

      await tester.pump(const Duration(seconds: 2));
      expect(controller.remainingSeconds, 58);
      expect(controller.isRunning, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();

      final pausedAt = controller.remainingSeconds;
      expect(controller.isPaused, isTrue);

      await tester.pump(const Duration(seconds: 3));
      expect(controller.remainingSeconds, pausedAt);

      await controller.resumeSession();
      await tester.pump(const Duration(seconds: 1));

      expect(controller.isRunning, isTrue);
      expect(controller.remainingSeconds, pausedAt - 1);
      await controller.resetForTesting();
    });

    testWidgets('overlay stays visible when navigating between pages',
        (tester) async {
      final controller = FocusSessionController.instance;
      await controller.ensureInitialized();
      await controller.startNewSession(durationMinutes: 1);

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) {
            return FocusSessionHost(child: child!);
          },
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const Scaffold(
                          body: Center(child: Text('Second page')),
                        ),
                      ),
                    );
                  },
                  child: const Text('Next'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(
          find.byKey(const Key('globalFocusSessionOverlay')), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Second page'), findsOneWidget);
      expect(
          find.byKey(const Key('globalFocusSessionOverlay')), findsOneWidget);
      await controller.resetForTesting();
    });
  });
}
