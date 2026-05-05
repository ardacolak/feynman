import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

class HeaderRow extends StatelessWidget {
  final VoidCallback? onLanguageTap;
  final VoidCallback? onProfileTap;
  final String displayName;
  final String? profileImageUrl;
  const HeaderRow({
    super.key,
    this.onLanguageTap,
    this.onProfileTap,
    this.displayName = 'Baran \u00d6ner',
    this.profileImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final currentLanguage = LocaleController.languages.firstWhere(
      (language) => language.code == LocaleController.instance.code,
      orElse: () => LocaleController.languages.first,
    );

    return Row(
      children: [
        Expanded(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: const Key('profileHeaderButton'),
              borderRadius: BorderRadius.circular(22),
              onTap: onProfileTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 37,
                      height: 37,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                              spreadRadius: -3)
                        ],
                      ),
                      child: ClipOval(
                        child: (profileImageUrl != null &&
                                profileImageUrl!.trim().isNotEmpty)
                            ? Image.network(
                                profileImageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _fallbackAvatar(),
                              )
                            : _fallbackAvatar(),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        AppStrings.of(context, 'hi_name',
                            args: {'name': displayName}),
                        style: const TextStyle(
                            color: Color(0xFF23252B),
                            fontSize: 23.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -.35,
                            height: 1),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        GestureDetector(
          key: const Key('languagePill'),
          behavior: HitTestBehavior.opaque,
          onTap: onLanguageTap,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE6E7EC)),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x13000000),
                    blurRadius: 12,
                    offset: Offset(0, 3),
                    spreadRadius: -5)
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  currentLanguage.flags,
                  style: const TextStyle(fontSize: 17),
                ),
                const SizedBox(width: 7),
                Text(LocaleController.instance.codeUpper,
                    style: const TextStyle(
                        color: Color(0xFF25272D),
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Widget _fallbackAvatar() {
  return const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7A4CC8), Color(0xFF252B46)]),
    ),
  );
}
