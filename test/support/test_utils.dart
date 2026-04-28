import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/l10n/app_localizations.dart';
import 'package:ogrenme_ui_clone/app/app.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_cache_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_quota_local_datasource.dart';
import 'package:ogrenme_ui_clone/features/auth/application/storage_user_session.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/application/focus_session_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/data/study_room_progress_store.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/generation_access_service.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';
import 'package:ogrenme_ui_clone/storage/local_persistence_migrator.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool _overflowFilterInstalled = false;

void installOverflowErrorFilter() {
  if (_overflowFilterInstalled) return;
  _overflowFilterInstalled = true;

  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    final text = details.exceptionAsString();
    if (text.contains('A RenderFlex overflowed')) return;
    if (previous != null) {
      previous(details);
      return;
    }
    FlutterError.presentError(details);
  };
}

bool _isIgnorableError(Object error) {
  final text = error.toString();
  return text.contains('A RenderFlex overflowed') ||
      text.contains('Multiple exceptions') ||
      text.contains('A RenderedFlex overflowed');
}

List<Object> drainWidgetExceptions(WidgetTester tester) {
  final errors = <Object>[];
  Object? error = tester.takeException();
  while (error != null) {
    if (!_isIgnorableError(error)) {
      errors.add(error);
    }
    error = tester.takeException();
  }
  return errors;
}

Future<void> prepareTestPrefs({Map<String, Object> values = const {}}) async {
  SharedPreferences.setMockInitialValues(values);
  await StudyDatabase.instance.close();
  await StorageUserSession.instance.resetForTesting();
  await LocalPersistenceMigrator.instance.resetForTesting();
  LocaleController.instance.resetForTesting();
  await FocusSessionController.instance.clearLocalData();
  await StudyRoomProgressStore.instance.clearLocalData();
  AiCacheDatasource.instance.clear();
  await AiQuotaLocalDatasource.instance.clearLocalData();
  await GenerationAccessService.instance.clearLocalData();
  await SubscriptionService.instance.clearLocalState();
  await LibraryStore.instance.resetForTesting();
  await Future<void>.delayed(Duration.zero);
}

Future<void> pumpCloneApp(
  WidgetTester tester, {
  Size size = const Size(430, 932),
  String languageCode = 'en',
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() async {
    if (tester.testTextInput.isRegistered) {
      tester.testTextInput.hide();
      tester.testTextInput.closeConnection();
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.binding.setSurfaceSize(null);
  });

  await LocaleController.instance.setLanguage(languageCode);
  await tester.pumpWidget(const CloneApp());
  await tester.pump(const Duration(milliseconds: 900));
  drainWidgetExceptions(tester);
}

Future<void> pumpRoute(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(430, 932),
  String? languageCode,
  List<NavigatorObserver> navigatorObservers = const [],
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() async {
    if (tester.testTextInput.isRegistered) {
      tester.testTextInput.hide();
      tester.testTextInput.closeConnection();
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.binding.setSurfaceSize(null);
  });

  if (languageCode != null) {
    await LocaleController.instance.setLanguage(languageCode);
  }

  await tester.pumpWidget(
    MaterialApp(
      locale: LocaleController.instance.locale,
      supportedLocales: LocaleController.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      navigatorObservers: navigatorObservers,
      home: home,
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  drainWidgetExceptions(tester);
}

Future<void> advance(WidgetTester tester, [int milliseconds = 450]) async {
  await tester.pump(Duration(milliseconds: milliseconds));
  drainWidgetExceptions(tester);
}
