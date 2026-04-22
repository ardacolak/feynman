import 'dart:math' as math;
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

// ─────────────────────── design constants ────────────────────────────────────

const _kBg = Color(0xFFF7F7F2);
const _kCard = Colors.white;
const _kBorder = Color(0xFFE5E7EB);
const _kTextDark = Color(0xFF111827);
const _kTextGray = Color(0xFF6B7280);
const _kGreen = Color(0xFF22C55E);
const _kGreenDark = Color(0xFF16A34A);
const _kGreenLight = Color(0xFFDCFCE7);
const _kYellow = Color(0xFFFBBF24);
const _kSoonBlue = Color(0xFF3B82F6);

// ─────────────────────── entry point ─────────────────────────────────────────

Future<void> showCreateSheet(BuildContext context) async {
  await GenerationAccessService.instance.ensureInitialized();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.36),
    builder: (sheetContext) => _CreateSheet(parentContext: context),
  );
}

// ─────────────────────── sheet ───────────────────────────────────────────────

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
        accent: const Color(0xFFEC4899),
        tint: const Color(0xFFFDF2F8),
        icon: Icons.mic_rounded,
        destination: const RecordAudioScreen(),
        premiumOnly: true,
      ),
      _CreateOption(
        key: const Key('optionUpload'),
        inputType: GenerationInputType.uploadedAudio,
        title: context.l10n.uploadAudio,
        subtitle: context.l10n.uploadAudioSubtitle,
        accent: const Color(0xFF3B82F6),
        tint: const Color(0xFFEFF6FF),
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
        accent: const Color(0xFF8B5CF6),
        tint: const Color(0xFFF5F3FF),
        icon: Icons.add_photo_alternate_outlined,
        destination: const CaptureTextImageScreen(),
      ),
      _CreateOption(
        key: const Key('optionYoutube'),
        inputType: GenerationInputType.youtube,
        title: context.l10n.youtubeVideo,
        subtitle: context.l10n.youtubeSubtitle,
        accent: const Color(0xFFEF4444),
        tint: const Color(0xFFFEF2F2),
        icon: Icons.smart_display_rounded,
        destination: const YouTubeScreen(),
        premiumOnly: true,
        popular: true,
      ),
      _CreateOption(
        key: const Key('optionPdf'),
        inputType: GenerationInputType.pdf,
        title: context.l10n.pdfBookOrDocument,
        subtitle: context.l10n.pdfSubtitle,
        accent: const Color(0xFF22C55E),
        tint: const Color(0xFFF0FDF4),
        icon: Icons.picture_as_pdf_rounded,
        destination: const GenerateFromPdfScreen(),
        premiumOnly: true,
      ),
      _CreateOption(
        key: const Key('optionCustom'),
        inputType: GenerationInputType.text,
        title: context.l10n.customText,
        subtitle: context.l10n.customTextSubtitle,
        accent: const Color(0xFF10B981),
        tint: const Color(0xFFECFDF5),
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
                      color: _kBg,
                      border: Border(
                          top: BorderSide(color: Color(0xFFE8E6F0))),
                    ),
                    child: Column(
                      key: const Key('createSheet'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Drag handle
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
                        // Header
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 18),
                          child: _CreateSheetHeader(
                            onClose: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Feature banner
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 18),
                          child: _FeatureBanner(snapshot: snapshot),
                        ),
                        const SizedBox(height: 14),
                        // Grid
                        if (options.isEmpty)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                                20, 12, 20, bottomPadding),
                            child: const Text(
                              'Live AI generation is not configured for this build yet.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _kTextGray,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                          )
                        else
                          Flexible(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(
                                  16, 0, 16, bottomPadding),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final wide =
                                      constraints.maxWidth >= 520;
                                  final compact =
                                      constraints.maxWidth < 350;
                                  return Column(
                                    children: [
                                      GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: wide ? 3 : 2,
                                          crossAxisSpacing: 12,
                                          mainAxisSpacing: 12,
                                          mainAxisExtent: wide
                                              ? 162
                                              : (compact ? 182 : 170),
                                        ),
                                        itemCount: options.length,
                                        itemBuilder: (context, index) {
                                          final option = options[index];
                                          return _CreateCard(
                                            key: option.key,
                                            option: option,
                                            entrance:
                                                _cardEntrance(index),
                                            showPremiumBadge:
                                                PremiumAccessPolicy
                                                        .locksEnabled &&
                                                    option.premiumOnly &&
                                                    !snapshot.hasPremium,
                                            onTap: () => _openFlow(
                                                option.destination),
                                          );
                                        },
                                      ),
                                      const _FooterNote(),
                                    ],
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

// ─────────────────────── header ──────────────────────────────────────────────

class _CreateSheetHeader extends StatelessWidget {
  final VoidCallback onClose;
  const _CreateSheetHeader({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Circle "+" with sparkles
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                shape: BoxShape.circle,
                border: Border.all(
                    color: _kGreen.withValues(alpha: 0.35), width: 1.5),
              ),
              child: const Icon(Icons.add_rounded, color: _kGreen, size: 34),
            ),
            Positioned(
              top: -7,
              right: -2,
              child: Icon(Icons.auto_awesome_rounded,
                  size: 13, color: _kYellow),
            ),
            Positioned(
              top: 2,
              left: -8,
              child: Icon(Icons.auto_awesome_rounded,
                  size: 9, color: _kYellow.withValues(alpha: 0.75)),
            ),
          ],
        ),
        const SizedBox(width: 12),
        // Title + subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.createSheetTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: _kTextDark,
                  height: 1.1,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Notes, games & more in just a few taps',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: _kTextGray,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // × close button
        GestureDetector(
          onTap: onClose,
          child: Container(
            key: const Key('createSheetClose'),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: const Icon(Icons.close_rounded,
                size: 20, color: Color(0xFF4B5563)),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────── feature banner ──────────────────────────────────────

class _FeatureBanner extends StatelessWidget {
  final GenerationAccessSnapshot snapshot;
  const _FeatureBanner({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final unlocked = snapshot.hasUnlimitedAccess;
    final title = unlocked
        ? 'Unlimited note generation'
        : context.l10n.freePlanGenerationSummary(
            snapshot.freeDailyGenerationLimit,
          );
    final subtitle = unlocked
        ? 'You have unlimited access to create notes and learning content.'
        : 'Upgrade to get unlimited AI-powered note generation.';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBBF7D0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Row(
        children: [
          // Medal icon
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 0, 12),
            child: _MedalWidget(),
          ),
          const SizedBox(width: 10),
          // Text content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: unlocked ? _kGreenDark : _kTextDark,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.2,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _kTextGray,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // ∞ + hills illustration
          if (unlocked) const _InfinityIllustration(),
        ],
      ),
    );
  }
}

class _MedalWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 54,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Circle
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: _kGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.star_rounded,
                color: Colors.white, size: 26),
          ),
          // Ribbon
          Positioned(
            bottom: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: _kGreenDark,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(3),
                  bottomRight: Radius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfinityIllustration extends StatelessWidget {
  const _InfinityIllustration();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(20),
        bottomRight: Radius.circular(20),
      ),
      child: SizedBox(
        width: 94,
        height: 76,
        child: Stack(
          children: [
            // Hills background
            Positioned.fill(
              child: CustomPaint(painter: _HillsPainter()),
            ),
            // ∞ symbol
            const Center(
              child: Text(
                '∞',
                style: TextStyle(
                  color: _kGreen,
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ),
            // Sparkles
            Positioned(
              top: 6,
              left: 8,
              child: Icon(Icons.auto_awesome_rounded,
                  size: 11, color: _kYellow),
            ),
            Positioned(
              top: 4,
              right: 14,
              child: Icon(Icons.auto_awesome_rounded,
                  size: 8, color: _kYellow.withValues(alpha: 0.8)),
            ),
            Positioned(
              bottom: 10,
              left: 10,
              child: Icon(Icons.auto_awesome_rounded,
                  size: 8,
                  color: _kGreen.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }
}

class _HillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..color = const Color(0xFFDCFCE7)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bg);

    final hills = Paint()
      ..color = const Color(0xFFBBF7D0)
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
          size.width * 0.2, size.height * 0.45, size.width * 0.4, size.height * 0.6)
      ..quadraticBezierTo(
          size.width * 0.6, size.height * 0.75, size.width * 0.8, size.height * 0.42)
      ..quadraticBezierTo(
          size.width * 0.9, size.height * 0.25, size.width, size.height * 0.52)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, hills);
  }

  @override
  bool shouldRepaint(_HillsPainter old) => false;
}

// ─────────────────────── option card ─────────────────────────────────────────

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
          child: GestureDetector(
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: () {
              setState(() => _pressed = false);
              if (!option.enabled) {
                final message = option.disabledMessage?.trim();
                if (message != null && message.isNotEmpty) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(message)));
                }
                return;
              }
              widget.onTap();
            },
            child: Container(
              decoration: BoxDecoration(
                color: _kCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _kBorder),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0F000000),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                    spreadRadius: -4,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 13, 13, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon row + badge
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: option.tint,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(option.icon,
                                  color: option.accent, size: 27),
                            ),
                            Positioned(
                              right: -5,
                              top: -4,
                              child: Icon(
                                Icons.auto_awesome_rounded,
                                size: 11,
                                color: option.accent.withValues(alpha: 0.45),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (widget.showPremiumBadge)
                          _PremiumBadge(color: option.accent)
                        else if (!option.enabled)
                          const _SoonBadge()
                        else if (option.popular)
                          const _PopularBadge(),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      option.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _kTextDark,
                        height: 1.2,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      option.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: _kTextGray,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Arrow button
                    _ArrowCircle(color: option.accent),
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

// ─────────────────────── badges ──────────────────────────────────────────────

class _SoonBadge extends StatelessWidget {
  const _SoonBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _kSoonBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border:
            Border.all(color: _kSoonBlue.withValues(alpha: 0.28)),
      ),
      child: const Text(
        'Soon',
        style: TextStyle(
          color: _kSoonBlue,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _PopularBadge extends StatelessWidget {
  const _PopularBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _kGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _kGreen.withValues(alpha: 0.28)),
      ),
      child: const Text(
        'Popular',
        style: TextStyle(
          color: _kGreen,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium_rounded, size: 11, color: color),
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

// ─────────────────────── arrow circle ────────────────────────────────────────

class _ArrowCircle extends StatelessWidget {
  final Color color;
  const _ArrowCircle({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.arrow_forward_rounded, color: color, size: 16),
    );
  }
}

// ─────────────────────── footer ──────────────────────────────────────────────

class _FooterNote extends StatelessWidget {
  const _FooterNote();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('⭐', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 5),
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: 'Learn anything. Your way. ',
                  style: TextStyle(
                    color: _kTextDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                TextSpan(
                  text: "We'll handle the rest.",
                  style: TextStyle(
                    color: _kTextGray,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          const Text('💚', style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}

// ─────────────────────── data model ──────────────────────────────────────────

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
  final bool popular;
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
    this.popular = false,
    this.disabledMessage,
  });
}
