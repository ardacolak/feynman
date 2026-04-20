import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/generation_access_service.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

enum _PlanType { weekly, yearly, monthly }

class _PlanData {
  final _PlanType type;
  final String title;
  final String subtitle;
  final String detailLabel;
  final String priceLabel;
  final Color accent;
  final String? badge;
  final String? footnote;
  final bool strikeDetailLabel;

  const _PlanData({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.detailLabel,
    required this.priceLabel,
    required this.accent,
    this.badge,
    this.footnote,
    this.strikeDetailLabel = false,
  });
}

class _FeatureData {
  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String subtitle;

  const _FeatureData({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
  });
}

class _PaywallPalette {
  static const Color background = Color(0xFFF6F1E8);
  static const Color surface = Color(0xFFFFFBF5);
  static const Color border = Color(0xFFE6DDD0);
  static const Color text = Color(0xFF171A24);
  static const Color muted = Color(0xFF6C7483);
  static const Color button = Color(0xFF4D71F2);
  static const Color buttonEnd = Color(0xFF6E8AF7);
  static const Color buttonDisabled = Color(0xFFB1B7C5);
}

class _PaywallScreenState extends State<PaywallScreen>
    with SingleTickerProviderStateMixin {
  _PlanType _selected = _PlanType.yearly;
  final SubscriptionService _subscriptionService = SubscriptionService.instance;
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..forward();
    _subscriptionService.addListener(_handleSubscriptionChanged);
    _bootstrap();
  }

  @override
  void dispose() {
    _subscriptionService.removeListener(_handleSubscriptionChanged);
    _entryController.dispose();
    super.dispose();
  }

  void _handleSubscriptionChanged() {
    if (!mounted) return;
    final next =
        _planTypeFromSubscription(_subscriptionService.snapshot.selectedOffer);
    if (_selected == next) {
      setState(() {});
      return;
    }
    setState(() => _selected = next);
  }

  Future<void> _bootstrap() async {
    await _subscriptionService.ensureInitialized();
    if (PremiumAccessPolicy.entryPointsEnabled) {
      await _subscriptionService.refreshOffers();
      await _subscriptionService.logPaywallShown();
    }
    if (!mounted) return;
    setState(() {
      _selected = _planTypeFromSubscription(
        _subscriptionService.snapshot.selectedOffer,
      );
    });
  }

  Future<void> _handleRestoreTap() async {
    final result = await _subscriptionService.restorePurchases();
    if (!mounted) return;
    _showActionFeedback(result);
  }

  Future<void> _handlePurchaseTap() async {
    await _subscriptionService.selectOffer(_subscriptionPlanFor(_selected));
    final result = await _subscriptionService.purchaseSelectedOffer();
    if (!mounted) return;
    _showActionFeedback(result);
  }

  void _showActionFeedback(SubscriptionActionResult result) {
    Color backgroundColor;
    switch (result.status) {
      case SubscriptionActionStatus.success:
        backgroundColor = const Color(0xFF2F6B4F);
        break;
      case SubscriptionActionStatus.pending:
        backgroundColor = const Color(0xFF8A6A16);
        break;
      case SubscriptionActionStatus.cancelled:
      case SubscriptionActionStatus.previewOnly:
        backgroundColor = const Color(0xFF545A67);
        break;
      case SubscriptionActionStatus.unavailable:
      case SubscriptionActionStatus.failed:
        backgroundColor = const Color(0xFF8B2E2C);
        break;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: backgroundColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subscription = _subscriptionService.snapshot;
    final plans = _buildPlanTiles(context, subscription);
    final planMap = <_PlanType, _PlanData>{
      for (final plan in plans) plan.type: plan,
    };
    final generationSnapshot = GenerationAccessService.instance.snapshot;
    final actionBusy =
        subscription.purchaseInProgress || subscription.restoreInProgress;
    final ctaDisabled = actionBusy ||
        subscription.hasPremium ||
        (subscription.offersLoading && !subscription.hasLoadedStoreOffers);
    final selectedPlan = planMap[_selected] ?? plans.first;
    final entryAnimation = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutCubic,
    );
    final inlineNotice = _inlineNoticeMessage(context, subscription);

    return Scaffold(
      backgroundColor: _PaywallPalette.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
              child: Row(
                children: [
                  TextButton.icon(
                    key: const Key('paywallRestore'),
                    style: TextButton.styleFrom(
                      foregroundColor: _PaywallPalette.text,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      backgroundColor: const Color(0xFFF0E6DA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: actionBusy ? null : _handleRestoreTap,
                    icon: Icon(
                      Icons.restart_alt_rounded,
                      size: 19,
                      color: actionBusy
                          ? _PaywallPalette.muted
                          : _PaywallPalette.text,
                    ),
                    label: Text(
                      subscription.restoreInProgress
                          ? context.l10n.restoringPurchases
                          : context.l10n.restore,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: actionBusy
                            ? _PaywallPalette.muted
                            : _PaywallPalette.text,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Material(
                    color: const Color(0xFFE8DDD0),
                    shape: const CircleBorder(),
                    child: IconButton(
                      key: const Key('paywallClose'),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 26,
                        color: _PaywallPalette.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FadeTransition(
                opacity: entryAnimation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(entryAnimation),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HeroSection(
                          subscription: subscription,
                          generationSnapshot: generationSnapshot,
                        ),
                        const SizedBox(height: 24),
                        _FeatureList(items: _buildFeatures(context)),
                        const SizedBox(height: 28),
                        Text(
                          context.l10n.openPremiumPlans,
                          style: const TextStyle(
                            color: _PaywallPalette.text,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            height: 1.05,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          selectedPlan.footnote ?? selectedPlan.subtitle,
                          style: const TextStyle(
                            color: _PaywallPalette.muted,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _CompactPlanTile(
                          key: _planKey(_PlanType.weekly),
                          plan: planMap[_PlanType.weekly]!,
                          selected: _selected == _PlanType.weekly,
                          onTap: actionBusy
                              ? null
                              : () => _selectPlan(_PlanType.weekly),
                        ),
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final shouldStack = constraints.maxWidth < 370;
                            final yearlyCard = _LargePlanCard(
                              key: _planKey(_PlanType.yearly),
                              plan: planMap[_PlanType.yearly]!,
                              selected: _selected == _PlanType.yearly,
                              onTap: actionBusy
                                  ? null
                                  : () => _selectPlan(_PlanType.yearly),
                            );
                            final monthlyCard = _LargePlanCard(
                              key: _planKey(_PlanType.monthly),
                              plan: planMap[_PlanType.monthly]!,
                              selected: _selected == _PlanType.monthly,
                              onTap: actionBusy
                                  ? null
                                  : () => _selectPlan(_PlanType.monthly),
                            );

                            if (shouldStack) {
                              return Column(
                                children: [
                                  yearlyCard,
                                  const SizedBox(height: 12),
                                  monthlyCard,
                                ],
                              );
                            }

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: yearlyCard),
                                const SizedBox(width: 12),
                                Expanded(child: monthlyCard),
                              ],
                            );
                          },
                        ),
                        if (inlineNotice != null) ...[
                          const SizedBox(height: 14),
                          _InlineNotice(
                            message: inlineNotice,
                            subscription: subscription,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _BottomActionBar(
              subscription: subscription,
              selectedPlan: selectedPlan,
              disabled: ctaDisabled,
              onTap: ctaDisabled ? null : _handlePurchaseTap,
              ctaLabel: _ctaLabel(subscription),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectPlan(_PlanType type) async {
    setState(() => _selected = type);
    await _subscriptionService.selectOffer(_subscriptionPlanFor(type));
  }

  List<_PlanData> _buildPlanTiles(
    BuildContext context,
    SubscriptionSnapshot subscription,
  ) {
    final fallbackPlans = _fallbackPlans(context);
    final offerByType = <_PlanType, SubscriptionOffer>{
      for (final offer in subscription.offers)
        _planTypeFromSubscription(offer.plan): offer,
    };

    return fallbackPlans.map(
      (fallback) {
        final offer = offerByType[fallback.type];
        if (offer == null) return fallback;
        return _PlanData(
          type: fallback.type,
          title: fallback.title,
          subtitle: fallback.subtitle,
          detailLabel: offer.detailLabel,
          priceLabel: offer.priceLabel,
          accent: fallback.accent,
          badge: fallback.badge,
          footnote: offer.introLabel,
        );
      },
    ).toList(growable: false);
  }

  List<_PlanData> _fallbackPlans(BuildContext context) {
    return [
      _PlanData(
        type: _PlanType.weekly,
        title: context.l10n.weeklyPlanTitle,
        subtitle: context.l10n.weeklyPlanSubtitle,
        detailLabel: context.l10n.previewOnly,
        priceLabel: 'TRY 286.99/${context.l10n.periodWeek}',
        accent: const Color(0xFFEF6D62),
      ),
      _PlanData(
        type: _PlanType.yearly,
        title: context.l10n.yearlyPlanTitle,
        subtitle: context.l10n.yearlyPlanSubtitle,
        detailLabel: '19,679.52 TL/${context.l10n.periodYear}',
        priceLabel: 'TRY 1,975.00/${context.l10n.periodYear}',
        accent: const Color(0xFF4D71F2),
        badge: context.l10n.bestOffer,
        strikeDetailLabel: true,
      ),
      _PlanData(
        type: _PlanType.monthly,
        title: context.l10n.monthlyPlanTitle,
        subtitle: context.l10n.monthlyPlanSubtitle,
        detailLabel: '1,639.96 TL/${context.l10n.periodMonth}',
        priceLabel: 'TRY 390.00/${context.l10n.periodMonth}',
        accent: const Color(0xFF7A63D8),
        badge: context.l10n.popular,
        strikeDetailLabel: true,
      ),
    ];
  }

  List<_FeatureData> _buildFeatures(BuildContext context) {
    return [
      _FeatureData(
        icon: Icons.mic_rounded,
        color: const Color(0xFFEF6D62),
        background: const Color(0xFFFFE6E1),
        title: context.l10n.recordAudio,
        subtitle: context.l10n.recordAudioSubtitle,
      ),
      _FeatureData(
        icon: Icons.graphic_eq_rounded,
        color: const Color(0xFF4C74F8),
        background: const Color(0xFFE3EEFF),
        title: context.l10n.uploadAudio,
        subtitle: context.l10n.uploadAudioSubtitle,
      ),
      _FeatureData(
        icon: Icons.smart_display_rounded,
        color: const Color(0xFFD62828),
        background: const Color(0xFFFFE5E8),
        title: context.l10n.youtubeVideo,
        subtitle: context.l10n.youtubeSubtitle,
      ),
      _FeatureData(
        icon: Icons.picture_as_pdf_rounded,
        color: const Color(0xFF33A271),
        background: const Color(0xFFE3F4EC),
        title: context.l10n.pdfBookOrDocument,
        subtitle: context.l10n.pdfSubtitle,
      ),
    ];
  }

  String _ctaLabel(SubscriptionSnapshot subscription) {
    if (subscription.purchaseInProgress) {
      return context.l10n.processingPurchase;
    }
    if (subscription.restoreInProgress) {
      return context.l10n.restoringPurchases;
    }
    if (subscription.offersLoading && !subscription.hasLoadedStoreOffers) {
      return context.l10n.loadingOffers;
    }
    if (subscription.hasPremium) {
      return context.l10n.premiumActiveLabel;
    }
    if (!subscription.storeSyncConfigured) {
      return context.l10n.previewPremium;
    }
    return context.l10n.startPremium;
  }

  String? _inlineNoticeMessage(
    BuildContext context,
    SubscriptionSnapshot subscription,
  ) {
    if (!subscription.storeSyncConfigured) {
      return context.l10n.billingPreviewModeMessage;
    }
    if (subscription.offersLoading && !subscription.hasLoadedStoreOffers) {
      return context.l10n.billingLoadingMessage;
    }
    if (subscription.paywallErrorMessage != null &&
        subscription.paywallErrorMessage!.trim().isNotEmpty) {
      return context.l10n.billingErrorMessage;
    }
    return null;
  }

  Key _planKey(_PlanType type) {
    switch (type) {
      case _PlanType.weekly:
        return const Key('planWeekly');
      case _PlanType.yearly:
        return const Key('planYearly');
      case _PlanType.monthly:
        return const Key('planMonthly');
    }
  }

  SubscriptionPlan _subscriptionPlanFor(_PlanType type) {
    switch (type) {
      case _PlanType.weekly:
        return SubscriptionPlan.weekly;
      case _PlanType.yearly:
        return SubscriptionPlan.yearly;
      case _PlanType.monthly:
        return SubscriptionPlan.monthly;
    }
  }

  _PlanType _planTypeFromSubscription(SubscriptionPlan plan) {
    switch (plan) {
      case SubscriptionPlan.free:
      case SubscriptionPlan.yearly:
        return _PlanType.yearly;
      case SubscriptionPlan.weekly:
        return _PlanType.weekly;
      case SubscriptionPlan.monthly:
        return _PlanType.monthly;
    }
  }
}

class _HeroSection extends StatelessWidget {
  final SubscriptionSnapshot subscription;
  final GenerationAccessSnapshot generationSnapshot;

  const _HeroSection({
    required this.subscription,
    required this.generationSnapshot,
  });

  @override
  Widget build(BuildContext context) {
    final summaryText = subscription.hasPremium
        ? context.l10n.premiumActiveSummary
        : generationSnapshot.summaryLabel;
    final supportingText = subscription.hasPremium
        ? context.l10n.unlimitedGenerationAvailable
        : context.l10n.freePlanGenerationSummary(
            generationSnapshot.freeDailyGenerationLimit,
          );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFCF8),
            Color(0xFFF5ECFF),
            Color(0xFFFFF2E4),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _PaywallPalette.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 24,
            spreadRadius: -16,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shouldStack = constraints.maxWidth < 360;
          final textContent = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: subscription.hasPremium
                      ? const Color(0xFFE5F6EC)
                      : const Color(0xFFE9E8FF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context.l10n.premium,
                  style: TextStyle(
                    color: subscription.hasPremium
                        ? const Color(0xFF287049)
                        : const Color(0xFF5951B4),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${context.l10n.premium}\n${context.l10n.createSheetTitle}',
                style: const TextStyle(
                  color: _PaywallPalette.text,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  height: 0.98,
                  letterSpacing: -1.15,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                supportingText,
                style: const TextStyle(
                  color: _PaywallPalette.muted,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: subscription.hasPremium
                      ? const Color(0xFFEAF8F1)
                      : const Color(0xFFF3EEFF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: subscription.hasPremium
                        ? const Color(0xFFC8E8D5)
                        : const Color(0xFFDED2FF),
                  ),
                ),
                child: Text(
                  summaryText,
                  style: TextStyle(
                    color: subscription.hasPremium
                        ? const Color(0xFF2F6B4F)
                        : const Color(0xFF5E44A4),
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          );

          const art = _HeroCluster();
          if (shouldStack) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                textContent,
                const SizedBox(height: 22),
                const Align(
                  alignment: Alignment.centerRight,
                  child: _HeroCluster(),
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: textContent),
              const SizedBox(width: 12),
              art,
            ],
          );
        },
      ),
    );
  }
}

class _HeroCluster extends StatelessWidget {
  const _HeroCluster();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 166,
      height: 176,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            left: 8,
            top: 16,
            child: _MiniModeCard(
              icon: Icons.graphic_eq_rounded,
              color: Color(0xFF4C74F8),
              background: Color(0xFFE6EEFF),
              angle: -0.22,
            ),
          ),
          const Positioned(
            right: 4,
            top: 0,
            child: _MiniModeCard(
              icon: Icons.smart_display_rounded,
              color: Color(0xFFD62828),
              background: Color(0xFFFFE7EA),
              angle: 0.16,
            ),
          ),
          const Positioned(
            left: 18,
            bottom: 0,
            child: _MiniModeCard(
              icon: Icons.picture_as_pdf_rounded,
              color: Color(0xFF33A271),
              background: Color(0xFFE4F5EC),
              angle: 0.12,
            ),
          ),
          const Positioned(
            right: 22,
            bottom: 10,
            child: _MiniModeCard(
              icon: Icons.add_photo_alternate_outlined,
              color: Color(0xFF7A63D8),
              background: Color(0xFFEEE9FF),
              angle: -0.1,
            ),
          ),
          Center(
            child: Container(
              width: 104,
              height: 128,
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFE8E1D7)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x15000000),
                    blurRadius: 28,
                    spreadRadius: -18,
                    offset: Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F1FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFF6B54D8),
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _HeroLine(width: 58),
                  const SizedBox(height: 8),
                  const _HeroLine(width: 46),
                  const SizedBox(height: 8),
                  const _HeroLine(width: 68),
                  const Spacer(),
                  const Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF33A271),
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: _HeroLine(
                          width: 42,
                          color: Color(0xFFE6EEF9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroLine extends StatelessWidget {
  final double width;
  final Color color;

  const _HeroLine({
    required this.width,
    this.color = const Color(0xFFE7E2D9),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

class _MiniModeCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final double angle;

  const _MiniModeCard({
    required this.icon,
    required this.color,
    required this.background,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.7)),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}

class _FeatureList extends StatelessWidget {
  final List<_FeatureData> items;

  const _FeatureList({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: _PaywallPalette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _PaywallPalette.border),
      ),
      child: Column(
        children: [
          for (int index = 0; index < items.length; index++) ...[
            _FeatureRow(item: items[index]),
            if (index != items.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF0E7DB),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final _FeatureData item;

  const _FeatureRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: item.background,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(item.icon, color: item.color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: const TextStyle(
                  color: _PaywallPalette.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.subtitle,
                style: const TextStyle(
                  color: _PaywallPalette.muted,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompactPlanTile extends StatelessWidget {
  final _PlanData plan;
  final bool selected;
  final VoidCallback? onTap;

  const _CompactPlanTile({
    super.key,
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFFFF1EC) : _PaywallPalette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: selected ? plan.accent : _PaywallPalette.border,
          width: selected ? 2 : 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Row(
            children: [
              _SelectionCircle(selected: selected, color: plan.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      style: const TextStyle(
                        color: _PaywallPalette.text,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      plan.subtitle,
                      style: const TextStyle(
                        color: _PaywallPalette.muted,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    plan.priceLabel,
                    style: TextStyle(
                      color: plan.accent,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    plan.detailLabel,
                    style: const TextStyle(
                      color: _PaywallPalette.muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LargePlanCard extends StatelessWidget {
  final _PlanData plan;
  final bool selected;
  final VoidCallback? onTap;

  const _LargePlanCard({
    super.key,
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1 : 0.99,
      duration: const Duration(milliseconds: 160),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? Colors.white : _PaywallPalette.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: selected ? plan.accent : _PaywallPalette.border,
            width: selected ? 2 : 1.2,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: plan.accent.withOpacity(0.12),
                    blurRadius: 26,
                    spreadRadius: -18,
                    offset: const Offset(0, 18),
                  ),
                ]
              : const [],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 212),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (plan.badge != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: plan.accent.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  plan.badge!,
                                  style: TextStyle(
                                    color: plan.accent,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                    height: 1,
                                  ),
                                ),
                              ),
                            if (plan.footnote != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF2F4FA),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  plan.footnote!,
                                  style: const TextStyle(
                                    color: Color(0xFF5A6272),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    height: 1,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _SelectionCircle(selected: selected, color: plan.accent),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    plan.title,
                    style: const TextStyle(
                      color: _PaywallPalette.text,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w900,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    plan.priceLabel,
                    style: TextStyle(
                      color: selected ? plan.accent : _PaywallPalette.text,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    plan.detailLabel,
                    style: TextStyle(
                      color: const Color(0xFF81889A),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      decoration: plan.strikeDetailLabel
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationThickness: plan.strikeDetailLabel ? 2 : null,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    plan.subtitle,
                    style: const TextStyle(
                      color: _PaywallPalette.muted,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionCircle extends StatelessWidget {
  final bool selected;
  final Color color;

  const _SelectionCircle({
    required this.selected,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.withOpacity(0.14),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 1.6),
        ),
        child: Icon(Icons.check_rounded, color: color, size: 20),
      );
    }

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD6DCE6), width: 1.6),
      ),
    );
  }
}

class _InlineNotice extends StatelessWidget {
  final String message;
  final SubscriptionSnapshot subscription;

  const _InlineNotice({
    required this.message,
    required this.subscription,
  });

  @override
  Widget build(BuildContext context) {
    final hasIssue = subscription.paywallErrorMessage != null &&
        subscription.paywallErrorMessage!.trim().isNotEmpty;
    final backgroundColor = hasIssue
        ? const Color(0xFFFFF0EC)
        : subscription.storeSyncConfigured
            ? const Color(0xFFFFF7EA)
            : const Color(0xFFF6F1FF);
    final borderColor = hasIssue
        ? const Color(0xFFFFC6B8)
        : subscription.storeSyncConfigured
            ? const Color(0xFFFFDFB1)
            : const Color(0xFFE2D5FF);
    final textColor = hasIssue
        ? const Color(0xFF9A4F38)
        : subscription.storeSyncConfigured
            ? const Color(0xFF94601A)
            : const Color(0xFF5E44A4);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            hasIssue ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
            color: textColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final SubscriptionSnapshot subscription;
  final _PlanData selectedPlan;
  final bool disabled;
  final VoidCallback? onTap;
  final String ctaLabel;

  const _BottomActionBar({
    required this.subscription,
    required this.selectedPlan,
    required this.disabled,
    required this.onTap,
    required this.ctaLabel,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding + 14),
      decoration: const BoxDecoration(
        color: Color(0xFFF9F4EC),
        border: Border(top: BorderSide(color: Color(0xFFE8DDD2))),
        boxShadow: [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 30,
            spreadRadius: -18,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            subscription.hasPremium
                ? subscription.premiumStatusLabel
                : selectedPlan.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _PaywallPalette.muted,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            key: const Key('paywallCTA'),
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: Ink(
              height: 64,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: disabled
                    ? null
                    : const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          _PaywallPalette.button,
                          _PaywallPalette.buttonEnd,
                        ],
                      ),
                color: disabled ? _PaywallPalette.buttonDisabled : null,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ctaLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.25,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    subscription.hasPremium
                        ? Icons.workspace_premium_rounded
                        : subscription.purchaseInProgress
                            ? Icons.hourglass_top_rounded
                            : Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
