import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';

void main() {
  group('Generation language normalization', () {
    test('normalizes canonical and legacy values', () {
      expect(normalizeGenerationLanguageCode('auto'), 'auto');
      expect(normalizeGenerationLanguageCode('Auto detect'), 'auto');
      expect(normalizeGenerationLanguageCode('en'), 'en');
      expect(normalizeGenerationLanguageCode('Turkce'), 'tr');
      expect(normalizeGenerationLanguageCode('T\u00fcrk\u00e7e'), 'tr');
      expect(normalizeGenerationLanguageCode('Spanish'), 'es');
      expect(normalizeGenerationLanguageCode('Espanol'), 'es');
      expect(normalizeGenerationLanguageCode('Deutsch'), 'de');
      expect(normalizeGenerationLanguageCode('Portuguese'), 'pt');
      expect(
        normalizeGenerationLanguageCode(
            '\u0420\u0443\u0441\u0441\u043a\u0438\u0439'),
        'ru',
      );
    });

    test('returns option metadata for legacy labels', () {
      final option = generationLanguageOption('Turkce');

      expect(option.code, 'tr');
      expect(option.autonym, 'T\u00fcrk\u00e7e');
      expect(option.englishName, 'Turkish');
    });

    test('localizes auto detect label and preserves autonyms', () {
      expect(
        generationLanguageLabelForLocale(const Locale('tr'), 'auto'),
        'Otomatik alg\u0131la',
      );
      expect(
        generationLanguageLabelForLocale(const Locale('tr'), 'tr'),
        'T\u00fcrk\u00e7e',
      );
      expect(generationLanguageInstruction('tr'), 'Write in Turkish.');
    });
  });
}
