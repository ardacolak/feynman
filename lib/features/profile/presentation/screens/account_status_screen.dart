import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/screens/paywall_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';

class AccountStatusScreen extends StatefulWidget {
  const AccountStatusScreen({super.key});

  @override
  State<AccountStatusScreen> createState() => _AccountStatusScreenState();
}

class _AccountStatusScreenState extends State<AccountStatusScreen> {
  final SubscriptionService _subscriptionService = SubscriptionService.instance;

  @override
  void initState() {
    super.initState();
    _subscriptionService.addListener(_handleSubscriptionChanged);
    _subscriptionService.ensureInitialized().then((_) {
      if (!PremiumAccessPolicy.entryPointsEnabled) return;
      _subscriptionService.refreshOffers();
    });
  }

  @override
  void dispose() {
    _subscriptionService.removeListener(_handleSubscriptionChanged);
    super.dispose();
  }

  void _handleSubscriptionChanged() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _handleRestoreTap() async {
    final result = await _subscriptionService.restorePurchases();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.status == SubscriptionActionStatus.failed ||
                result.status == SubscriptionActionStatus.unavailable
            ? const Color(0xFF8B2E2C)
            : const Color(0xFF2F6B4F),
      ),
    );
  }

  Future<void> _openPaywall(BuildContext context) async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => const PaywallScreen(),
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
                begin: const Offset(0, 0.022),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6E8EE)),
      ),
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final subscription = _subscriptionService.snapshot;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F6F8),
        elevation: 0,
        title: Text(
          context.l10n.accountStatus,
          style: const TextStyle(
            color: Color(0xFF12131A),
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF252732)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _card(
                child: Row(
                  children: [
                    Icon(
                      subscription.hasPremium
                          ? Icons.workspace_premium_rounded
                          : Icons.auto_fix_high_rounded,
                      color: const Color(0xFF6A7183),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.l10n.currentPlan,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF171923),
                        ),
                      ),
                    ),
                    Text(
                      subscription.currentPlanLabel,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF171923),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.billingStatus,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF171923),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _StatusLine(
                      title: context.l10n.selectedOffer,
                      value: subscription.selectedOfferLabel,
                    ),
                    _StatusLine(
                      title: context.l10n.checkout,
                      value: subscription.checkoutStatusLabel,
                    ),
                    _StatusLine(
                      title: context.l10n.restore,
                      value: subscription.restoreStatusLabel,
                    ),
                    _StatusLine(
                      title: context.l10n.storeSync,
                      value: subscription.storeSyncLabel,
                    ),
                    _StatusLine(
                      title: context.l10n.premium,
                      value: subscription.premiumStatusLabel,
                    ),
                    if (subscription.activeProductId != null)
                      _StatusLine(
                        title: context.l10n.product,
                        value: subscription.activeProductId!,
                      ),
                    if (subscription.profileId != null)
                      _StatusLine(
                        title: context.l10n.profileId,
                        value: subscription.profileId!,
                      ),
                    if (subscription.customerUserId != null)
                      _StatusLine(
                        title: context.l10n.customerId,
                        value: subscription.customerUserId!,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.currentProductValue,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF171923),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _BenefitItem(
                      text: context.l10n.accountBenefitGeneration,
                    ),
                    _BenefitItem(
                      text: context.l10n.accountBenefitReview,
                    ),
                    _BenefitItem(
                      text: context.l10n.accountBenefitProgress,
                    ),
                    _BenefitItem(text: context.l10n.accountBenefitOrganize),
                  ],
                ),
              ),
              if (PremiumAccessPolicy.entryPointsEnabled) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF30343C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () => _openPaywall(context),
                    child: Text(
                      context.l10n.openPremiumPlans,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed:
                      subscription.restoreInProgress ? null : _handleRestoreTap,
                  child: Text(
                    subscription.restoreInProgress
                        ? context.l10n.restoringPurchases
                        : context.l10n.restorePurchasesCta,
                    style: const TextStyle(
                      color: Color(0xFF5372F0),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subscription.storeSyncConfigured
                      ? 'Purchases now flow through Adapty. Keep the dashboard placement and the premium access level aligned with this app build before opening sales.'
                      : 'Adapty is not active in this build yet. Pass ADAPTY_PUBLIC_SDK_KEY and optionally ADAPTY_PAYWALL_PLACEMENT_ID / ADAPTY_ACCESS_LEVEL_PREMIUM to enable live billing.',
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF7A8090),
                    height: 1.3,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  final String title;
  final String value;

  const _StatusLine({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF5E6573),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14.2,
                color: Color(0xFF1F2430),
                height: 1.32,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final String text;
  const _BenefitItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              size: 18, color: Color(0xFF3AAB7D)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14.5,
                color: Color(0xFF2A2D38),
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
