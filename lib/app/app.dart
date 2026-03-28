import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:ogrenme_ui_clone/l10n/app_localizations.dart';
import 'package:ogrenme_ui_clone/app/theme/app_theme.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/progress/focus_session_widgets.dart';
import 'package:ogrenme_ui_clone/screens/auth/welcome_login_screen.dart';

class CloneApp extends StatefulWidget {
  const CloneApp({super.key});

  @override
  State<CloneApp> createState() => _CloneAppState();
}

class _CloneAppState extends State<CloneApp> {
  final LocaleController _localeController = LocaleController.instance;

  @override
  void initState() {
    super.initState();
    _localeController.ensureInitialized();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _localeController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: _localeController.locale,
          supportedLocales: LocaleController.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return FocusSessionHost(
              child: MediaQuery(
                data: mq.copyWith(textScaler: const TextScaler.linear(1.0)),
                child: child!,
              ),
            );
          },
          theme: AppTheme.light(_localeController.locale),
          home: const AppStartGate(),
        );
      },
    );
  }
}
