import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:ogrenme_ui_clone/create/generation_models.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import '../screens/create/voice_upload_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/capture_text_image_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/generate_from_pdf_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/generate_from_text_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/record_audio_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/youtube_screen.dart';
import 'package:ogrenme_ui_clone/subscription/generation_access_service.dart';

Future<void> showCreateSheet(BuildContext context) async {
  await GenerationAccessService.instance.ensureInitialized();
  if (!context.mounted) return;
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
    final options = <_CreateOption>[
      _CreateOption(
        key: const Key('optionRecord'),
        inputType: GenerationInputType.recordedAudio,
        title: context.l10n.recordAudio,
        subtitle: context.l10n.recordAudioSubtitle,
        background: const Color(0xFFCFD1DC),
        iconBg: const Color(0xFFF6F6F8),
        icon: Icons.mic_rounded,
        iconColor: const Color(0xFFEF6D62),
        destination: const RecordAudioScreen(),
        premiumOnly: true,
      ),
      _CreateOption(
        key: const Key('optionUpload'),
        inputType: GenerationInputType.uploadedAudio,
        title: context.l10n.uploadAudio,
        subtitle: context.l10n.uploadAudioSubtitle,
        background: const Color(0xFFA7D3FA),
        iconBg: const Color(0xFFD8EAFF),
        icon: Icons.graphic_eq_rounded,
        iconColor: const Color(0xFF4C74F8),
        destination: const UploadAudioScreen(),
        premiumOnly: true,
      ),
      _CreateOption(
        key: const Key('optionCapture'),
        inputType: GenerationInputType.capturedTextImage,
        title: context.l10n.captureTextOrImage,
        subtitle: context.l10n.captureTextOrImageSubtitle,
        background: const Color(0xFFC7AEF3),
        iconBg: const Color(0xFFDCCBF9),
        icon: Icons.add_photo_alternate_outlined,
        iconColor: const Color(0xFF7A63D8),
        destination: const CaptureTextImageScreen(),
      ),
      _CreateOption(
        key: const Key('optionYoutube'),
        inputType: GenerationInputType.youtube,
        title: context.l10n.youtubeVideo,
        subtitle: context.l10n.youtubeSubtitle,
        background: const Color(0xFFF4B9C8),
        iconBg: const Color(0xFFFBE2E8),
        icon: Icons.smart_display_rounded,
        iconColor: const Color(0xFFD62828),
        destination: const YouTubeScreen(),
        premiumOnly: true,
      ),
      _CreateOption(
        key: const Key('optionPdf'),
        inputType: GenerationInputType.pdf,
        title: context.l10n.pdfBookOrDocument,
        subtitle: context.l10n.pdfSubtitle,
        background: const Color(0xFFA7DEC7),
        iconBg: const Color(0xFFDDF3E9),
        icon: Icons.picture_as_pdf_rounded,
        iconColor: const Color(0xFFDF4A43),
        destination: const GenerateFromPdfScreen(),
        premiumOnly: true,
      ),
      _CreateOption(
        key: const Key('optionCustom'),
        inputType: GenerationInputType.text,
        title: context.l10n.customText,
        subtitle: context.l10n.customTextSubtitle,
        background: const Color(0xFFABE0AB),
        iconBg: const Color(0xFFDDF3DE),
        icon: Icons.text_fields_rounded,
        iconColor: const Color(0xFF4D9D53),
        destination: const GenerateFromTextScreen(),
      ),
    ]
        .where(
          (option) => AppEnvironment.shouldExposeCreateFlow(option.inputType),
        )
        .toList(growable: false);

    final bottomPadding = MediaQuery.of(context).padding.bottom + 16;

    return SafeArea(
      top: false,
      child: AnimatedBuilder(
        animation: GenerationAccessService.instance,
        builder: (context, _) {
          final snapshot = GenerationAccessService.instance.snapshot;
          return Container(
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
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 360;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: compact ? 28 : 31,
                                color: const Color(0xFF232323),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  context.l10n.createSheetTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: compact ? 28 : 34,
                                    fontWeight: FontWeight.w800,
                                    height: 1.05,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                              IconButton(
                                key: const Key('createSheetClose'),
                                onPressed: () => Navigator.of(context).pop(),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: compact ? 30 : 34,
                                  color: const Color(0xFF333333),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: snapshot.hasPremium
                                  ? const Color(0xFFEAF8F1)
                                  : const Color(0xFFF7F3FF),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: snapshot.hasPremium
                                    ? const Color(0xFFBFE4CD)
                                    : const Color(0xFFE0D0FF),
                              ),
                            ),
                            child: Text(
                              snapshot.hasPremium
                                  ? context.l10n.premiumActiveSummary
                                  : context.l10n.freePlanGenerationSummary(
                                      snapshot.freeDailyGenerationLimit,
                                    ),
                              style: TextStyle(
                                color: snapshot.hasPremium
                                    ? const Color(0xFF296246)
                                    : const Color(0xFF5E44A4),
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Flexible(
                  child: options.isEmpty
                      ? Padding(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            18,
                            20,
                            bottomPadding,
                          ),
                          child: const Text(
                            'Live AI generation is not configured for this build yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF61697A),
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding:
                              EdgeInsets.fromLTRB(16, 10, 16, bottomPadding),
                          itemBuilder: (context, index) {
                            final option = options[index];
                            return _CreateTile(
                              key: option.key,
                              option: option,
                              showPremiumBadge:
                                  option.premiumOnly && !snapshot.hasPremium,
                              onTap: () => _openFlow(option.destination),
                            );
                          },
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemCount: options.length,
                        ),
                ),
              ],
            ),
          );
        },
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
  final bool showPremiumBadge;
  final VoidCallback onTap;
  const _CreateTile({
    super.key,
    required this.option,
    required this.showPremiumBadge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        return Material(
          color: option.background,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            splashColor: Colors.white.withOpacity(0.22),
            highlightColor: Colors.white.withOpacity(0.08),
            child: Container(
              constraints: BoxConstraints(minHeight: compact ? 94 : 102),
              padding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: compact ? 10 : 12,
              ),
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
                    width: compact ? 48 : 52,
                    height: compact ? 48 : 52,
                    decoration: BoxDecoration(
                      color: option.iconBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      option.icon,
                      color: option.iconColor,
                      size: compact ? 28 : 31,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                option.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: compact ? 22 : 24,
                                  height: 1.0,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            if (showPremiumBadge) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2D3138),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  context.l10n.premiumBadge,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: compact ? 4 : 5),
                        Text(
                          option.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 15 : 16,
                            height: 1.15,
                            color: const Color(0xFF5D6374),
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
      },
    );
  }
}

class _CreateOption {
  final Key key;
  final GenerationInputType inputType;
  final String title;
  final String subtitle;
  final Color background;
  final Color iconBg;
  final IconData icon;
  final Color iconColor;
  final Widget destination;
  final bool premiumOnly;
  const _CreateOption({
    required this.key,
    required this.inputType,
    required this.title,
    required this.subtitle,
    required this.background,
    required this.iconBg,
    required this.icon,
    required this.iconColor,
    required this.destination,
    this.premiumOnly = false,
  });
}
