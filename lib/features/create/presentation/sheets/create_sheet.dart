import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/capture_text_image_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_from_pdf_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_from_text_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/record_audio_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/voice_upload_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/youtube_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/generation_access_service.dart';

const Color _sheetBackground = Color(0xFFFCF6FC);
const Color _surface = Color(0xFFFFFEFD);
const Color _border = Color(0xFFE8E6F0);
const Color _textPrimary = Color(0xFF181922);
const Color _textSecondary = Color(0xFF5C6070);

Future<void> showCreateSheet(BuildContext context) async {
  await GenerationAccessService.instance.ensureInitialized();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.36),
    builder: (sheetContext) {
      return _CreateSheet(parentContext: context);
    },
  );
}

class _CreateSheet extends StatefulWidget {
  final BuildContext parentContext;
  const _CreateSheet({required this.parentContext});

  @override
  State<_CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends State<_CreateSheet>
    with TickerProviderStateMixin {
  late final AnimationController _sheetController;
  late final AnimationController _gridController;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _sheetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _gridController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fade = CurvedAnimation(parent: _sheetController, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.07),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _sheetController, curve: Curves.easeOutCubic),
    );
    _sheetController.forward();
    _gridController.forward();
  }

  @override
  void dispose() {
    _sheetController.dispose();
    _gridController.dispose();
    super.dispose();
  }

  Animation<double> _cardEntrance(int index) {
    final start = index * 0.10;
    final end = (start + 0.55).clamp(0.0, 1.0);
    return CurvedAnimation(
      parent: _gridController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = <_CreateOption>[
      _CreateOption(
        key: const Key('optionRecord'),
        inputType: GenerationInputType.recordedAudio,
        title: context.l10n.recordAudio,
        subtitle: context.l10n.recordAudioSubtitle,
        accent: const Color(0xFFF86A73),
        tint: const Color(0xFFFFEEF0),
        icon: Icons.mic_rounded,
        destination: const RecordAudioScreen(),
        premiumOnly: true,
      ),
      _CreateOption(
        key: const Key('optionUpload'),
        inputType: GenerationInputType.uploadedAudio,
        title: context.l10n.uploadAudio,
        subtitle: context.l10n.uploadAudioSubtitle,
        accent: const Color(0xFF4B63F3),
        tint: const Color(0xFFEFF3FF),
        icon: Icons.graphic_eq_rounded,
        destination: const UploadAudioScreen(),
        premiumOnly: true,
        enabled: false,
        disabledMessage:
            'Upload Audio is coming soon while offline transcription is being completed.',
      ),
      _CreateOption(
        key: const Key('optionCapture'),
        inputType: GenerationInputType.capturedTextImage,
        title: context.l10n.captureTextOrImage,
        subtitle: context.l10n.captureTextOrImageSubtitle,
        accent: const Color(0xFF8A70F3),
        tint: const Color(0xFFF5EEFF),
        icon: Icons.add_photo_alternate_outlined,
        destination: const CaptureTextImageScreen(),
      ),
      _CreateOption(
        key: const Key('optionYoutube'),
        inputType: GenerationInputType.youtube,
        title: context.l10n.youtubeVideo,
        subtitle: context.l10n.youtubeSubtitle,
        accent: const Color(0xFFE6464D),
        tint: const Color(0xFFFFF0F1),
        icon: Icons.smart_display_rounded,
        destination: const YouTubeScreen(),
        premiumOnly: true,
      ),
      _CreateOption(
        key: const Key('optionPdf'),
        inputType: GenerationInputType.pdf,
        title: context.l10n.pdfBookOrDocument,
        subtitle: context.l10n.pdfSubtitle,
        accent: const Color(0xFF2EC8BC),
        tint: const Color(0xFFE9FAF6),
        icon: Icons.picture_as_pdf_rounded,
        destination: const GenerateFromPdfScreen(),
        premiumOnly: true,
      ),
      _CreateOption(
        key: const Key('optionCustom'),
        inputType: GenerationInputType.text,
        title: context.l10n.customText,
        subtitle: context.l10n.customTextSubtitle,
        accent: const Color(0xFF4FA7A6),
        tint: const Color(0xFFEAF7F7),
        icon: Icons.text_fields_rounded,
        destination: const GenerateFromTextScreen(),
      ),
    ]
        .where((o) => AppEnvironment.shouldExposeCreateFlow(o.inputType))
        .toList(growable: false);

    final media = MediaQuery.of(context);
    final bottomPadding = media.padding.bottom + 20;
    final maxSheetHeight = media.size.height * 0.92;

    return SafeArea(
      top: false,
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: AnimatedBuilder(
            animation: GenerationAccessService.instance,
            builder: (context, _) {
              final snapshot = GenerationAccessService.instance.snapshot;
              return ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxSheetHeight),
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(30)),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: _sheetBackground,
                      border: Border(top: BorderSide(color: _border)),
                    ),
                    child: Column(
                      key: const Key('createSheet'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),
                        Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD7D3E0),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: _CreateSheetHeader(
                            title: context.l10n.createSheetTitle,
                            onClose: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: _AccessSummaryPill(snapshot: snapshot),
                        ),
                        const SizedBox(height: 14),
                        if (options.isEmpty)
                          Padding(
                            padding:
                                EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
                            child: const Text(
                              'Live AI generation is not configured for this build yet.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _textSecondary,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                          )
                        else
                          Flexible(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                bottomPadding,
                              ),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final wide = constraints.maxWidth >= 520;
                                  final compact = constraints.maxWidth < 350;
                                  return GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: wide ? 3 : 2,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      mainAxisExtent:
                                          wide ? 138 : (compact ? 158 : 148),
                                    ),
                                    itemCount: options.length,
                                    itemBuilder: (context, index) {
                                      final option = options[index];
                                      return _CreateCard(
                                        key: option.key,
                                        option: option,
                                        entrance: _cardEntrance(index),
                                        showPremiumBadge:
                                            PremiumAccessPolicy.locksEnabled &&
                                                option.premiumOnly &&
                                                !snapshot.hasPremium,
                                        onTap: () =>
                                            _openFlow(option.destination),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _openFlow(Widget destination) {
    Navigator.of(widget.parentContext).pop();
    Future<void>.delayed(const Duration(milliseconds: 130), () {
      if (!widget.parentContext.mounted) return;
      Navigator.of(widget.parentContext).push(_buildRoute(destination));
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

class _CreateSheetHeader extends StatelessWidget {
  final String title;
  final VoidCallback onClose;
  const _CreateSheetHeader({
    required this.title,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF484D57), Color(0xFF30343C)],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 18,
                offset: Offset(0, 6),
                spreadRadius: -8,
              ),
            ],
          ),
          child: const Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 30,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.08,
              letterSpacing: 0,
              color: _textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE6E7EC)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x13000000),
                blurRadius: 12,
                offset: Offset(0, 3),
                spreadRadius: -5,
              ),
            ],
          ),
          child: IconButton(
            key: const Key('createSheetClose'),
            onPressed: onClose,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 42, height: 42),
            icon: const Icon(
              Icons.close_rounded,
              color: Color(0xFF25272D),
              size: 21,
            ),
          ),
        ),
      ],
    );
  }
}

class _AccessSummaryPill extends StatelessWidget {
  final GenerationAccessSnapshot snapshot;
  const _AccessSummaryPill({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final unlocked = snapshot.hasUnlimitedAccess;
    final accent = unlocked ? const Color(0xFF2EC8BC) : const Color(0xFF8A70F3);
    final tint = unlocked ? const Color(0xFFE9FAF6) : const Color(0xFFF5EEFF);
    final label = unlocked
        ? snapshot.summaryLabel
        : context.l10n.freePlanGenerationSummary(
            snapshot.freeDailyGenerationLimit,
          );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(13, 12, 14, 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 9),
            spreadRadius: -12,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              unlocked
                  ? Icons.workspace_premium_rounded
                  : Icons.info_outline_rounded,
              size: 19,
              color: accent,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                height: 1.28,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateCard extends StatefulWidget {
  final _CreateOption option;
  final Animation<double> entrance;
  final bool showPremiumBadge;
  final VoidCallback onTap;
  const _CreateCard({
    super.key,
    required this.option,
    required this.entrance,
    required this.showPremiumBadge,
    required this.onTap,
  });

  @override
  State<_CreateCard> createState() => _CreateCardState();
}

class _CreateCardState extends State<_CreateCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final option = widget.option;
    return FadeTransition(
      opacity: widget.entrance,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.10),
          end: Offset.zero,
        ).animate(widget.entrance),
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 20,
                  spreadRadius: -12,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Material(
              color: _surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: _border),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTapDown: (_) => setState(() => _pressed = true),
                onTapCancel: () => setState(() => _pressed = false),
                onTap: () {
                  setState(() => _pressed = false);
                  if (!option.enabled) {
                    final message = option.disabledMessage?.trim();
                    if (message != null && message.isNotEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(message)),
                      );
                    }
                    return;
                  }
                  widget.onTap();
                },
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              option.accent.withValues(alpha: 0.95),
                              option.accent.withValues(alpha: 0.18),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(13, 15, 13, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: option.tint,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Icon(
                                  option.icon,
                                  color: option.accent,
                                  size: 24,
                                ),
                              ),
                              const Spacer(),
                              if (widget.showPremiumBadge)
                                _PremiumBadge(color: option.accent)
                              else if (!option.enabled)
                                _SoonBadge(color: option.accent)
                              else
                                _ArrowBubble(color: option.accent),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            option.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: _textPrimary,
                              height: 1.15,
                              letterSpacing: 0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            option.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.8,
                              color: _textSecondary,
                              height: 1.22,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumBadge extends StatelessWidget {
  final Color color;
  const _PremiumBadge({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 82),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.workspace_premium_rounded,
              size: 11,
              color: color,
            ),
            const SizedBox(width: 3),
            Text(
              context.l10n.premiumBadge,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArrowBubble extends StatelessWidget {
  final Color color;
  const _ArrowBubble({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.arrow_forward_rounded,
        color: color,
        size: 17,
      ),
    );
  }
}

class _SoonBadge extends StatelessWidget {
  final Color color;
  const _SoonBadge({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 70),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'Soon',
          style: TextStyle(
            color: color,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}

class _CreateOption {
  final Key key;
  final GenerationInputType inputType;
  final String title;
  final String subtitle;
  final Color accent;
  final Color tint;
  final IconData icon;
  final Widget destination;
  final bool premiumOnly;
  final bool enabled;
  final String? disabledMessage;
  const _CreateOption({
    required this.key,
    required this.inputType,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.tint,
    required this.icon,
    required this.destination,
    this.premiumOnly = false,
    this.enabled = true,
    this.disabledMessage,
  });
}
