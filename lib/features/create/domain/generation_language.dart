import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';

class GenerationLanguageOption {
  final String code;
  final String autonym;
  final String englishName;

  const GenerationLanguageOption({
    required this.code,
    required this.autonym,
    required this.englishName,
  });
}

const List<GenerationLanguageOption> generationLanguages =
    <GenerationLanguageOption>[
  GenerationLanguageOption(
    code: 'auto',
    autonym: 'Auto',
    englishName: 'Auto detect',
  ),
  GenerationLanguageOption(
    code: 'en',
    autonym: 'English',
    englishName: 'English',
  ),
  GenerationLanguageOption(
    code: 'tr',
    autonym: 'T\u00fcrk\u00e7e',
    englishName: 'Turkish',
  ),
  GenerationLanguageOption(
    code: 'es',
    autonym: 'Espa\u00f1ol',
    englishName: 'Spanish',
  ),
  GenerationLanguageOption(
    code: 'de',
    autonym: 'Deutsch',
    englishName: 'German',
  ),
  GenerationLanguageOption(
    code: 'fr',
    autonym: 'Fran\u00e7ais',
    englishName: 'French',
  ),
  GenerationLanguageOption(
    code: 'it',
    autonym: 'Italiano',
    englishName: 'Italian',
  ),
  GenerationLanguageOption(
    code: 'pt',
    autonym: 'Portugu\u00eas',
    englishName: 'Portuguese',
  ),
  GenerationLanguageOption(
    code: 'zh',
    autonym: '\u4e2d\u6587',
    englishName: 'Chinese',
  ),
  GenerationLanguageOption(
    code: 'ja',
    autonym: '\u65e5\u672c\u8a9e',
    englishName: 'Japanese',
  ),
  GenerationLanguageOption(
    code: 'ko',
    autonym: '\ud55c\uad6d\uc5b4',
    englishName: 'Korean',
  ),
  GenerationLanguageOption(
    code: 'ar',
    autonym: '\u0627\u0644\u0639\u0631\u0628\u064a\u0629',
    englishName: 'Arabic',
  ),
  GenerationLanguageOption(
    code: 'ru',
    autonym: '\u0420\u0443\u0441\u0441\u043a\u0438\u0439',
    englishName: 'Russian',
  ),
];

GenerationLanguageOption generationLanguageOption(String rawValue) {
  final code = normalizeGenerationLanguageCode(rawValue);
  for (final option in generationLanguages) {
    if (option.code == code) {
      return option;
    }
  }
  return generationLanguages.first;
}

String normalizeGenerationLanguageCode(String? rawValue) {
  final raw = rawValue?.trim() ?? '';
  if (raw.isEmpty) {
    return 'auto';
  }

  final lower = raw.toLowerCase();
  switch (lower) {
    case 'auto':
    case 'auto detect':
    case 'autodetect':
    case 'auto-detect':
    case 'auto-detected':
      return 'auto';
    case 'en':
    case 'english':
      return 'en';
    case 'tr':
    case 'turkish':
    case 't\u00fcrk\u00e7e':
    case 'tÃ¼rkÃ§e':
    case 'turkce':
    case 'tÃ£Â¼rkÃ£Â§e':
      return 'tr';
    case 'es':
    case 'spanish':
    case 'espa\u00f1ol':
    case 'espaÃ±ol':
    case 'espanol':
    case 'espaÃ£Â±ol':
      return 'es';
    case 'de':
    case 'german':
    case 'deutsch':
      return 'de';
    case 'fr':
    case 'french':
    case 'fran\u00e7ais':
    case 'franÃ§ais':
    case 'francais':
    case 'franÃ£Â§ais':
      return 'fr';
    case 'it':
    case 'italian':
    case 'italiano':
      return 'it';
    case 'pt':
    case 'portuguese':
    case 'portugu\u00eas':
    case 'portuguÃªs':
    case 'portugues':
    case 'portuguÃ£Âªs':
      return 'pt';
    case 'zh':
    case 'chinese':
    case '\u4e2d\u6587':
    case 'ä¸­æ–‡':
    case 'Ã¤Â¸Â­Ã¦â€“â€¡':
      return 'zh';
    case 'ja':
    case 'japanese':
    case '\u65e5\u672c\u8a9e':
    case 'æ—¥æœ¬èªž':
    case 'Ã¦â€”Â¥Ã¦Å“Â¬Ã¨ÂªÅ¾':
      return 'ja';
    case 'ko':
    case 'korean':
    case '\ud55c\uad6d\uc5b4':
    case 'í•œêµ­ì–´':
    case 'Ã­â€¢Å“ÃªÂµÂ­Ã¬â€“Â´':
      return 'ko';
    case 'ar':
    case 'arabic':
    case '\u0627\u0644\u0639\u0631\u0628\u064a\u0629':
    case 'Ø§Ù„Ø¹Ø±Ø¨ÙŠØ©':
    case 'Ã¸Â§Ã¹â€žÃ¸Â¹Ã¸Â±Ã¸Â¨Ã¹Å¡Ã¸Â©':
      return 'ar';
    case 'ru':
    case 'russian':
    case '\u0440\u0443\u0441\u0441\u043a\u0438\u0439':
    case 'Ñ€ÑƒÑÑÐºÐ¸Ð¹':
    case 'Ã±â‚¬Ã±Æ’Ã±ÂÃ±ÂÃ°ÂºÃ°Â¸Ã°Â¹':
      return 'ru';
  }

  return 'auto';
}

String generationLanguageDropdownLabel(BuildContext context, String rawValue) {
  final option = generationLanguageOption(rawValue);
  if (option.code == 'auto') {
    return context.l10n.autoDetectLanguage;
  }
  return option.autonym;
}

String generationLanguageLabelForLocale(Locale locale, String rawValue) {
  final option = generationLanguageOption(rawValue);
  if (option.code == 'auto') {
    return appLocalizationsForLocale(locale).autoDetectLanguage;
  }
  return option.autonym;
}

String generationLanguageInstruction(String rawValue) {
  final option = generationLanguageOption(rawValue);
  if (option.code == 'auto') {
    return 'Use the source language.';
  }
  return 'Write in ${option.englishName}.';
}
