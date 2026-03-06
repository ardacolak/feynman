import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

class HeaderRow extends StatelessWidget {
  final VoidCallback? onLanguageTap;
  final String displayName;
  const HeaderRow({
    super.key,
    this.onLanguageTap,
    this.displayName = 'Baran \u00d6ner',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 37,
          height: 37,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF7A4CC8), Color(0xFF252B46)]),
            boxShadow: [
              BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                  spreadRadius: -3)
            ],
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            AppStrings.of(context, 'hi_name', args: {'name': displayName}),
            style: const TextStyle(
                color: Color(0xFF23252B),
                fontSize: 23.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -.35,
                height: 1),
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
                const MiniFlagUS(),
                const SizedBox(width: 5),
                const MiniFlagIS(),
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

class MiniFlagUS extends StatelessWidget {
  const MiniFlagUS({super.key});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          width: 22,
          height: 15,
          child: Stack(children: [
            Container(color: Colors.white),
            for (int i = 0; i < 7; i++)
              Positioned(
                  top: i * 2.2,
                  left: 0,
                  right: 0,
                  child:
                      Container(height: 1.1, color: const Color(0xFFD9505A))),
            Positioned(
                left: 0,
                top: 0,
                child: Container(
                    width: 9, height: 8, color: const Color(0xFF3564B0))),
          ]),
        ),
      );
}

class MiniFlagIS extends StatelessWidget {
  const MiniFlagIS({super.key});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          width: 22,
          height: 15,
          child: Stack(children: [
            Container(color: const Color(0xFF2D57A4)),
            Center(
                child: Container(width: 22, height: 3.1, color: Colors.white)),
            Center(
                child: Container(width: 3.1, height: 15, color: Colors.white)),
            Center(
                child: Container(
                    width: 22, height: 1.5, color: const Color(0xFFE04E56))),
            Center(
                child: Container(
                    width: 1.5, height: 15, color: const Color(0xFFE04E56))),
          ]),
        ),
      );
}
