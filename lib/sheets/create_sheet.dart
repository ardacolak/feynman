import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/screens/create/capture_text_image_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/generate_from_pdf_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/generate_from_text_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/record_audio_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/upload_audio_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/youtube_screen.dart';

Future<void> showCreateSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.32),
    builder: (sheetContext) {
      return _CreateSheet(parentContext: context);
    },
  );
}

class _CreateSheet extends StatelessWidget {
  final BuildContext parentContext;
  const _CreateSheet({required this.parentContext});

  @override
  Widget build(BuildContext context) {
    const options = <_CreateOption>[
      _CreateOption(
        key: Key('optionRecord'),
        title: 'Record Audio',
        subtitle: 'Generate a note from any audio recording',
        background: Color(0xFFCFD1DC),
        iconBg: Color(0xFFF6F6F8),
        icon: Icons.mic_rounded,
        iconColor: Color(0xFFEF6D62),
        destination: RecordAudioScreen(),
      ),
      _CreateOption(
        key: Key('optionUpload'),
        title: 'Upload Audio',
        subtitle: 'Upload an audio file to generate a topic',
        background: Color(0xFFA7D3FA),
        iconBg: Color(0xFFD8EAFF),
        icon: Icons.graphic_eq_rounded,
        iconColor: Color(0xFF4C74F8),
        destination: UploadAudioScreen(),
      ),
      _CreateOption(
        key: Key('optionCapture'),
        title: 'Capture Text or Image',
        subtitle: 'Capture anything to generate a topic',
        background: Color(0xFFC7AEF3),
        iconBg: Color(0xFFDCCBF9),
        icon: Icons.add_photo_alternate_outlined,
        iconColor: Color(0xFF7A63D8),
        destination: CaptureTextImageScreen(),
      ),
      _CreateOption(
        key: Key('optionYoutube'),
        title: 'YouTube Video',
        subtitle: 'Enter a youtube video link to generate a topic',
        background: Color(0xFFF4B9C8),
        iconBg: Color(0xFFFBE2E8),
        icon: Icons.smart_display_rounded,
        iconColor: Color(0xFFD62828),
        destination: YouTubeScreen(),
      ),
      _CreateOption(
        key: Key('optionPdf'),
        title: 'PDF book or document',
        subtitle: 'Upload a pdf document to generate a topic',
        background: Color(0xFFA7DEC7),
        iconBg: Color(0xFFDDF3E9),
        icon: Icons.picture_as_pdf_rounded,
        iconColor: Color(0xFFDF4A43),
        destination: GenerateFromPdfScreen(),
      ),
      _CreateOption(
        key: Key('optionCustom'),
        title: 'Custom text',
        subtitle: 'Enter custom text to generate a topic',
        background: Color(0xFFABE0AB),
        iconBg: Color(0xFFDDF3DE),
        icon: Icons.text_fields_rounded,
        iconColor: Color(0xFF4D9D53),
        destination: GenerateFromTextScreen(),
      ),
    ];

    final bottomPadding = MediaQuery.of(context).padding.bottom + 16;

    return SafeArea(
      top: false,
      child: Container(
        key: const Key('createSheet'),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 58,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFD2D6DE),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 8, 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 31,
                    color: Color(0xFF232323),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Create Note/Game/Learning',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('createSheetClose'),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 34,
                      color: Color(0xFF333333),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.fromLTRB(16, 10, 16, bottomPadding),
                itemBuilder: (context, index) {
                  final option = options[index];
                  return _CreateTile(
                    key: option.key,
                    option: option,
                    onTap: () => _openFlow(option.destination),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemCount: options.length,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openFlow(Widget destination) {
    Navigator.of(parentContext).pop();
    Future<void>.delayed(const Duration(milliseconds: 130), () {
      if (!parentContext.mounted) return;
      Navigator.of(parentContext).push(_buildRoute(destination));
    });
  }

  Route<dynamic> _buildRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.035),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _CreateTile extends StatelessWidget {
  final _CreateOption option;
  final VoidCallback onTap;
  const _CreateTile({super.key, required this.option, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: option.background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: Colors.white.withOpacity(0.22),
        highlightColor: Colors.white.withOpacity(0.08),
        child: Container(
          height: 86,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.45)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D11142A),
                blurRadius: 12,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: option.iconBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(option.icon, color: option.iconColor, size: 31),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: const TextStyle(
                        fontSize: 26,
                        height: 1.0,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      option.subtitle,
                      style: const TextStyle(
                        fontSize: 18,
                        height: 1.15,
                        color: Color(0xFF5D6374),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateOption {
  final Key key;
  final String title;
  final String subtitle;
  final Color background;
  final Color iconBg;
  final IconData icon;
  final Color iconColor;
  final Widget destination;
  const _CreateOption({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.background,
    required this.iconBg,
    required this.icon,
    required this.iconColor,
    required this.destination,
  });
}
