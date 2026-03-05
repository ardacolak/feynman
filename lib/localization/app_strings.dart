import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

class AppStrings {
  static const Map<String, Map<String, String>> _values = {
    'en': {
      'hi_name': 'Hi, {name}!',
      'my_library': 'My Library',
      'all_notes': 'All Notes',
      'settings': 'Settings',
      'change_language': 'Change Language',
      'change_language_helper': 'Change the language used in the app',
      'back': 'Back',
      'restore': 'Restore',
      'get_now': 'Get Now',
      'start_learning': 'Start\nLearning',
      'create_notes': 'Create Notes',
      'back_to_school': 'Back to school',
      'sale_50_off': 'Sale 50% off',
    },
    'es': {
      'hi_name': '\u00a1Hola, {name}!',
      'my_library': 'Mi Biblioteca',
      'all_notes': 'Todas las notas',
      'settings': 'Ajustes',
      'change_language': 'Cambiar idioma',
      'change_language_helper': 'Cambia el idioma usado en la app',
      'back': 'Volver',
      'restore': 'Restaurar',
      'get_now': 'Obtener ahora',
      'start_learning': 'Empezar\naprendizaje',
      'create_notes': 'Crear notas',
      'back_to_school': 'Regreso a clases',
      'sale_50_off': '50% de descuento',
    },
    'zh': {
      'hi_name': '\u4f60\u597d\uff0c{name}\uff01',
      'my_library': '\u6211\u7684\u8d44\u6599\u5e93',
      'all_notes': '\u5168\u90e8\u7b14\u8bb0',
      'settings': '\u8bbe\u7f6e',
      'change_language': '\u66f4\u6539\u8bed\u8a00',
      'change_language_helper': '\u66f4\u6539\u5e94\u7528\u4f7f\u7528\u7684\u8bed\u8a00',
      'back': '\u8fd4\u56de',
      'restore': '\u6062\u590d',
      'get_now': '\u7acb\u5373\u83b7\u53d6',
      'start_learning': '\u5f00\u59cb\n\u5b66\u4e60',
      'create_notes': '\u521b\u5efa\u7b14\u8bb0',
      'back_to_school': '\u8fd4\u6821\u5b63',
      'sale_50_off': '5\u6298\u4f18\u60e0',
    },
    'ar': {
      'hi_name': '\u0645\u0631\u062d\u0628\u064b\u0627\u060c {name}!',
      'my_library': '\u0645\u0643\u062a\u0628\u062a\u064a',
      'all_notes': '\u0643\u0644 \u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a',
      'settings': '\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a',
      'change_language': '\u062a\u063a\u064a\u064a\u0631 \u0627\u0644\u0644\u063a\u0629',
      'change_language_helper':
          '\u062a\u063a\u064a\u064a\u0631 \u0627\u0644\u0644\u063a\u0629 \u0627\u0644\u0645\u0633\u062a\u062e\u062f\u0645\u0629 \u0641\u064a \u0627\u0644\u062a\u0637\u0628\u064a\u0642',
      'back': '\u0631\u062c\u0648\u0639',
      'restore': '\u0627\u0633\u062a\u0639\u0627\u062f\u0629',
      'get_now': '\u0627\u062d\u0635\u0644 \u0627\u0644\u0622\u0646',
      'start_learning': '\u0627\u0628\u062f\u0623\n\u0627\u0644\u062a\u0639\u0644\u0651\u0645',
      'create_notes': '\u0625\u0646\u0634\u0627\u0621 \u0645\u0644\u0627\u062d\u0638\u0627\u062a',
      'back_to_school':
          '\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0645\u062f\u0631\u0633\u0629',
      'sale_50_off': '\u062e\u0635\u0645 50%',
    },
    'pt': {
      'hi_name': 'Oi, {name}!',
      'my_library': 'Minha Biblioteca',
      'all_notes': 'Todas as notas',
      'settings': 'Configura\u00e7\u00f5es',
      'change_language': 'Mudar idioma',
      'change_language_helper': 'Mude o idioma usado no app',
      'back': 'Voltar',
      'restore': 'Restaurar',
      'get_now': 'Obter agora',
      'start_learning': 'Come\u00e7ar\naprendizagem',
      'create_notes': 'Criar notas',
      'back_to_school': 'Volta \u00e0s aulas',
      'sale_50_off': 'Promo\u00e7\u00e3o 50% off',
    },
    'ru': {
      'hi_name': '\u041f\u0440\u0438\u0432\u0435\u0442, {name}!',
      'my_library': '\u041c\u043e\u044f \u0431\u0438\u0431\u043b\u0438\u043e\u0442\u0435\u043a\u0430',
      'all_notes': '\u0412\u0441\u0435 \u0437\u0430\u043c\u0435\u0442\u043a\u0438',
      'settings': '\u041d\u0430\u0441\u0442\u0440\u043e\u0439\u043a\u0438',
      'change_language': '\u0421\u043c\u0435\u043d\u0438\u0442\u044c \u044f\u0437\u044b\u043a',
      'change_language_helper':
          '\u0418\u0437\u043c\u0435\u043d\u0438\u0442\u0435 \u044f\u0437\u044b\u043a \u043f\u0440\u0438\u043b\u043e\u0436\u0435\u043d\u0438\u044f',
      'back': '\u041d\u0430\u0437\u0430\u0434',
      'restore': '\u0412\u043e\u0441\u0441\u0442\u0430\u043d\u043e\u0432\u0438\u0442\u044c',
      'get_now': '\u041f\u043e\u043b\u0443\u0447\u0438\u0442\u044c',
      'start_learning':
          '\u041d\u0430\u0447\u0430\u0442\u044c\n\u043e\u0431\u0443\u0447\u0435\u043d\u0438\u0435',
      'create_notes':
          '\u0421\u043e\u0437\u0434\u0430\u0442\u044c \u0437\u0430\u043c\u0435\u0442\u043a\u0438',
      'back_to_school': '\u0421\u043d\u043e\u0432\u0430 \u0432 \u0448\u043a\u043e\u043b\u0443',
      'sale_50_off': '\u0421\u043a\u0438\u0434\u043a\u0430 50%',
    },
    'ja': {
      'hi_name': '\u3053\u3093\u306b\u3061\u306f\u3001{name}\uff01',
      'my_library': '\u30de\u30a4\u30e9\u30a4\u30d6\u30e9\u30ea',
      'all_notes': '\u3059\u3079\u3066\u306e\u30ce\u30fc\u30c8',
      'settings': '\u8a2d\u5b9a',
      'change_language': '\u8a00\u8a9e\u3092\u5909\u66f4',
      'change_language_helper':
          '\u30a2\u30d7\u30ea\u3067\u4f7f\u7528\u3059\u308b\u8a00\u8a9e\u3092\u5909\u66f4\u3057\u307e\u3059',
      'back': '\u623b\u308b',
      'restore': '\u5fa9\u5143',
      'get_now': '\u4eca\u3059\u3050',
      'start_learning': '\u5b66\u7fd2\u3092\n\u958b\u59cb',
      'create_notes': '\u30ce\u30fc\u30c8\u3092\u4f5c\u6210',
      'back_to_school': '\u65b0\u5b66\u671f',
      'sale_50_off': '50%\u30aa\u30d5',
    },
    'de': {
      'hi_name': 'Hi, {name}!',
      'my_library': 'Meine Bibliothek',
      'all_notes': 'Alle Notizen',
      'settings': 'Einstellungen',
      'change_language': 'Sprache \u00e4ndern',
      'change_language_helper': '\u00c4ndere die Sprache der App',
      'back': 'Zur\u00fcck',
      'restore': 'Wiederherstellen',
      'get_now': 'Jetzt holen',
      'start_learning': 'Lernen\nstarten',
      'create_notes': 'Notizen erstellen',
      'back_to_school': 'Zur\u00fcck zur Schule',
      'sale_50_off': '50% Rabatt',
    },
    'it': {
      'hi_name': 'Ciao, {name}!',
      'my_library': 'La mia libreria',
      'all_notes': 'Tutte le note',
      'settings': 'Impostazioni',
      'change_language': 'Cambia lingua',
      'change_language_helper': 'Cambia la lingua usata nell\'app',
      'back': 'Indietro',
      'restore': 'Ripristina',
      'get_now': 'Ottieni ora',
      'start_learning': 'Inizia\nstudio',
      'create_notes': 'Crea note',
      'back_to_school': 'Ritorno a scuola',
      'sale_50_off': 'Sconto 50%',
    },
    'vi': {
      'hi_name': 'Xin ch\u00e0o, {name}!',
      'my_library': 'Th\u01b0 vi\u1ec7n c\u1ee7a t\u00f4i',
      'all_notes': 'T\u1ea5t c\u1ea3 ghi ch\u00fa',
      'settings': 'C\u00e0i \u0111\u1eb7t',
      'change_language': '\u0110\u1ed5i ng\u00f4n ng\u1eef',
      'change_language_helper':
          'Thay \u0111\u1ed5i ng\u00f4n ng\u1eef d\u00f9ng trong \u1ee9ng d\u1ee5ng',
      'back': 'Quay l\u1ea1i',
      'restore': 'Kh\u00f4i ph\u1ee5c',
      'get_now': 'Nh\u1eadn ngay',
      'start_learning': 'B\u1eaft \u0111\u1ea7u\nh\u1ecdc',
      'create_notes': 'T\u1ea1o ghi ch\u00fa',
      'back_to_school': 'Tr\u1edf l\u1ea1i tr\u01b0\u1eddng',
      'sale_50_off': 'Gi\u1ea3m 50%',
    },
  };

  static String tr(
    String key, {
    Map<String, String>? args,
    Locale? locale,
  }) {
    final languageCode =
        (locale ?? LocaleController.instance.locale).languageCode;
    var value = _values[languageCode]?[key] ?? _values['en']?[key] ?? key;
    if (args != null) {
      args.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }

  static String of(
    BuildContext context,
    String key, {
    Map<String, String>? args,
  }) {
    return tr(key, args: args, locale: Localizations.localeOf(context));
  }
}
