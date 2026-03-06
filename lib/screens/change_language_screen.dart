import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

class ChangeLanguageScreen extends StatelessWidget {
  const ChangeLanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LocaleController.instance;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF1F1F5),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF1F1F5),
            elevation: 0,
            centerTitle: true,
            leadingWidth: 96,
            leading: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                AppStrings.of(context, 'back'),
                style: const TextStyle(
                  fontSize: 20,
                  color: Color(0xFF2A2B32),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            title: Text(
              AppStrings.of(context, 'change_language'),
              style: const TextStyle(
                fontSize: 24,
                color: Color(0xFF0F1116),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.translate_rounded,
                      color: Color(0xFF171924),
                      size: 34,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppStrings.of(context, 'change_language_helper'),
                        style: const TextStyle(
                          fontSize: 23 * 0.72,
                          color: Color(0xFF171924),
                          fontWeight: FontWeight.w600,
                          height: 1.12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (final language in LocaleController.languages) ...[
                  _LanguageTile(
                    key: Key('lang_${language.code}'),
                    language: language,
                    selected: controller.isSelected(language.code),
                    onTap: () => controller.setLanguage(language.code),
                  ),
                  if (language != LocaleController.languages.last)
                    const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageTile({
    super.key,
    required this.language,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF3A3A3D) : const Color(0xFFDCDCE2),
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: onTap,
        child: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                language.flags,
                style: const TextStyle(fontSize: 30 * 0.62),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  language.label,
                  style: TextStyle(
                    fontSize: 24 * 0.72,
                    color: selected ? const Color(0xFFEDEEF2) : Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (selected)
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFF11D36D),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x3300B95A),
                        blurRadius: 9,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
