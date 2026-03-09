import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguage {
  final String code;
  final String flags;
  final String label;
  final Locale locale;

  const AppLanguage({
    required this.code,
    required this.flags,
    required this.label,
    required this.locale,
  });
}

class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController instance = LocaleController._();
  static const String _prefsKey = 'app_language_code';

  static const List<AppLanguage> languages = [
    AppLanguage(
      code: 'en',
      flags: '\u{1F1FA}\u{1F1F8} \u{1F1EC}\u{1F1E7}',
      label: 'English',
      locale: Locale('en'),
    ),
    AppLanguage(
      code: 'tr',
      flags: '\u{1F1F9}\u{1F1F7}',
      label: 'T\u00fcrk\u00e7e',
      locale: Locale('tr'),
    ),
    AppLanguage(
      code: 'es',
      flags: '\u{1F1EA}\u{1F1F8} \u{1F1F2}\u{1F1FD}',
      label: 'Espa\u00f1ol',
      locale: Locale('es'),
    ),
    AppLanguage(
      code: 'zh',
      flags: '\u{1F1E8}\u{1F1F3} \u{1F1F9}\u{1F1FC} \u{1F1ED}\u{1F1F0}',
      label: '\u4e2d\u6587',
      locale: Locale('zh'),
    ),
    AppLanguage(
      code: 'ar',
      flags: '\u{1F1F8}\u{1F1E6}',
      label: '\u0627\u0644\u0639\u0631\u0628\u064a\u0629',
      locale: Locale('ar'),
    ),
    AppLanguage(
      code: 'pt',
      flags: '\u{1F1F5}\u{1F1F9} \u{1F1E7}\u{1F1F7}',
      label: 'Portugu\u00eas',
      locale: Locale('pt'),
    ),
    AppLanguage(
      code: 'ru',
      flags: '\u{1F1F7}\u{1F1FA}',
      label: '\u0420\u0443\u0441\u0441\u043a\u0438\u0439',
      locale: Locale('ru'),
    ),
    AppLanguage(
      code: 'ja',
      flags: '\u{1F1EF}\u{1F1F5}',
      label: '\u65e5\u672c\u8a9e',
      locale: Locale('ja'),
    ),
    AppLanguage(
      code: 'de',
      flags: '\u{1F1E9}\u{1F1EA}',
      label: 'Deutsch',
      locale: Locale('de'),
    ),
    AppLanguage(
      code: 'it',
      flags: '\u{1F1EE}\u{1F1F9}',
      label: 'Italiano',
      locale: Locale('it'),
    ),
    AppLanguage(
      code: 'vi',
      flags: '\u{1F1FB}\u{1F1F3}',
      label: 'Ti\u1ebfng Vi\u1ec7t',
      locale: Locale('vi'),
    ),
  ];

  Locale _locale = const Locale('en');
  bool _initialized = false;

  Locale get locale => _locale;
  String get code => _locale.languageCode;
  String get codeUpper => _locale.languageCode.toUpperCase();

  static List<Locale> get supportedLocales =>
      languages.map((e) => e.locale).toList(growable: false);

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
    final prefs = await SharedPreferences.getInstance();
    _locale = resolveInitialLocale(
      savedCode: prefs.getString(_prefsKey),
      deviceLocales: WidgetsBinding.instance.platformDispatcher.locales,
    );
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    final normalizedCode = normalizeLanguageCode(code);
    if (normalizedCode == null) return;
    final match = languages.where((l) => l.code == normalizedCode);
    if (match.isEmpty) return;
    if (_locale.languageCode == normalizedCode) return;
    _locale = match.first.locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, normalizedCode);
  }

  bool isSelected(String code) => _locale.languageCode == code;

  void resetForTesting() {
    _initialized = false;
    _locale = const Locale('en');
  }

  static Locale resolveInitialLocale({
    String? savedCode,
    Iterable<Locale>? deviceLocales,
  }) {
    final saved = normalizeLanguageCode(savedCode);
    if (saved != null) {
      final savedLocale = localeForCode(saved);
      if (savedLocale != null) return savedLocale;
    }

    for (final locale in deviceLocales ?? const <Locale>[]) {
      final supported = localeForCode(locale.languageCode);
      if (supported != null) return supported;
    }

    return const Locale('en');
  }

  static Locale resolveSupportedLocale(Locale locale) {
    return localeForCode(locale.languageCode) ?? const Locale('en');
  }

  static Locale? localeForCode(String? code) {
    final normalizedCode = normalizeLanguageCode(code);
    if (normalizedCode == null) return null;
    for (final language in languages) {
      if (language.code == normalizedCode) return language.locale;
    }
    return null;
  }

  static String? normalizeLanguageCode(String? code) {
    final normalized = code?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) return null;
    for (final language in languages) {
      if (language.code == normalized) return language.code;
    }
    return null;
  }
}
