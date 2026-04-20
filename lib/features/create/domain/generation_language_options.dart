import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';

final List<String> generationLanguageOptions = generationLanguages
    .map((language) => language.code)
    .toList(growable: false);
