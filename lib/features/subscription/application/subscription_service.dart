import 'dart:async';

import 'package:adapty_flutter/adapty_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/l10n/app_localizations.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SubscriptionPlan {
  free,
  weekly,
  monthly,
  yearly,
}

enum SubscriptionActionStatus {
  success,
  pending,
  cancelled,
  previewOnly,
  unavailable,
  failed,
}

class SubscriptionOffer {
  final SubscriptionPlan plan;
  final String vendorProductId;
  final String title;
  final String priceLabel;
  final String detailLabel;
  final String? introLabel;

  const SubscriptionOffer({
    required this.plan,
    required this.vendorProductId,
    required this.title,
    required this.priceLabel,
    required this.detailLabel,
    this.introLabel,
  });
}

class SubscriptionActionResult {
  final SubscriptionActionStatus status;
  final String message;

  const SubscriptionActionResult({
    required this.status,
    required this.message,
  });

  bool get isSuccess => status == SubscriptionActionStatus.success;
}

class SubscriptionSnapshot {
  final SubscriptionPlan currentPlan;
  final SubscriptionPlan selectedOffer;
  final DateTime? lastRestoreRequestedAt;
  final DateTime? lastCheckoutVisitAt;
  final int restoreRequestCount;
  final int checkoutVisitCount;
  final bool storeSyncConfigured;
  final bool offersLoading;
  final bool purchaseInProgress;
  final bool restoreInProgress;
  final List<SubscriptionOffer> offers;
  final String? paywallErrorMessage;
  final String? profileId;
  final String? customerUserId;
  final String? activeProductId;
  final DateTime? premiumExpiresAt;
  final bool isTestUser;

  const SubscriptionSnapshot({
    required this.currentPlan,
    required this.selectedOffer,
    required this.lastRestoreRequestedAt,
    required this.lastCheckoutVisitAt,
    required this.restoreRequestCount,
    required this.checkoutVisitCount,
    required this.storeSyncConfigured,
    required this.offersLoading,
    required this.purchaseInProgress,
    required this.restoreInProgress,
    required this.offers,
    required this.paywallErrorMessage,
    required this.profileId,
    required this.customerUserId,
    required this.activeProductId,
    required this.premiumExpiresAt,
    required this.isTestUser,
  });

  bool get hasPremium =>
      !PremiumAccessPolicy.unlocksAllFeatures &&
      currentPlan != SubscriptionPlan.free;
  bool get hasLoadedStoreOffers => offers.isNotEmpty;

  String get currentPlanLabel {
    final l10n = _currentL10n();
    if (PremiumAccessPolicy.unlocksAllFeatures) return l10n.free;
    if (currentPlan == SubscriptionPlan.free) return l10n.free;
    if (activeProductId != null && activeProductId!.trim().isNotEmpty) {
      return '${_labelFor(currentPlan)} ${l10n.premium}';
    }
    return l10n.premium;
  }

  String get selectedOfferLabel => _labelFor(selectedOffer);

  String get storeSyncLabel {
    final l10n = _currentL10n();
    if (!storeSyncConfigured) return l10n.adaptyNotConfigured;
    if (paywallErrorMessage != null && paywallErrorMessage!.trim().isNotEmpty) {
      return l10n.adaptyConnectedPaywallUnavailable;
    }
    if (offersLoading) return l10n.syncingStoreProducts;
    if (offers.isNotEmpty) return l10n.adaptyConnected;
    return l10n.adaptyConnectedNoProducts;
  }

  String get restoreStatusLabel {
    final l10n = _currentL10n();
    if (restoreRequestCount == 0 || lastRestoreRequestedAt == null) {
      return l10n.noRestoreRequestYet;
    }
    return l10n.lastRestoreRequestLabel(_relativeDate(lastRestoreRequestedAt!));
  }

  String get checkoutStatusLabel {
    final l10n = _currentL10n();
    if (checkoutVisitCount == 0 || lastCheckoutVisitAt == null) {
      return l10n.pricingNotOpenedYet;
    }
    return l10n.lastCheckoutVisitLabel(_relativeDate(lastCheckoutVisitAt!));
  }

  String get premiumStatusLabel {
    final l10n = _currentL10n();
    if (PremiumAccessPolicy.unlocksAllFeatures) {
      return l10n.noPremiumEntitlement;
    }
    if (!hasPremium) return l10n.noPremiumEntitlement;
    if (premiumExpiresAt == null) return l10n.premiumActiveLabel;
    return l10n.premiumActiveUntilLabel(_dateLabel(premiumExpiresAt!));
  }
}

class SubscriptionService extends ChangeNotifier {
  SubscriptionService._();

  static final SubscriptionService instance = SubscriptionService._();

  static const String _currentPlanKey = 'subscription.current_plan';
  static const String _selectedOfferKey = 'subscription.selected_offer';
  static const String _lastRestoreRequestedAtKey =
      'subscription.last_restore_requested_at';
  static const String _lastCheckoutVisitAtKey =
      'subscription.last_checkout_visit_at';
  static const String _restoreRequestCountKey =
      'subscription.restore_request_count';
  static const String _checkoutVisitCountKey =
      'subscription.checkout_visit_count';
  static const String _adaptyCustomerUserIdKey =
      'subscription.adapty_customer_user_id';

  static const String _adaptyPublicSdkKey = String.fromEnvironment(
    'ADAPTY_PUBLIC_SDK_KEY',
  );
  static const String _adaptyPaywallPlacementId = String.fromEnvironment(
    'ADAPTY_PAYWALL_PLACEMENT_ID',
    defaultValue: 'main_paywall',
  );
  static const String _adaptyPremiumAccessLevelId = String.fromEnvironment(
    'ADAPTY_ACCESS_LEVEL_PREMIUM',
    defaultValue: 'premium',
  );

  final Adapty _adapty = Adapty();

  SharedPreferences? _prefs;
  Future<void>? _loading;
  StreamSubscription<AdaptyProfile>? _profileSubscription;
  bool _initialized = false;
  bool _adaptyListenersAttached = false;

  SubscriptionPlan _currentPlan = SubscriptionPlan.free;
  SubscriptionPlan _selectedOffer = SubscriptionPlan.yearly;
  DateTime? _lastRestoreRequestedAt;
  DateTime? _lastCheckoutVisitAt;
  int _restoreRequestCount = 0;
  int _checkoutVisitCount = 0;

  bool _offersLoading = false;
  bool _purchaseInProgress = false;
  bool _restoreInProgress = false;
  String? _paywallErrorMessage;
  String? _profileId;
  String? _customerUserId;
  String? _activeProductId;
  DateTime? _premiumExpiresAt;
  bool _isTestUser = false;

  List<SubscriptionOffer> _offers = const <SubscriptionOffer>[];
  Map<SubscriptionPlan, AdaptyPaywallProduct> _productsByPlan =
      <SubscriptionPlan, AdaptyPaywallProduct>{};
  AdaptyPaywall? _loadedPaywall;

  SubscriptionSnapshot get snapshot => SubscriptionSnapshot(
        currentPlan: _currentPlan,
        selectedOffer: _selectedOffer,
        lastRestoreRequestedAt: _lastRestoreRequestedAt,
        lastCheckoutVisitAt: _lastCheckoutVisitAt,
        restoreRequestCount: _restoreRequestCount,
        checkoutVisitCount: _checkoutVisitCount,
        storeSyncConfigured: _isAdaptyConfigured,
        offersLoading: _offersLoading,
        purchaseInProgress: _purchaseInProgress,
        restoreInProgress: _restoreInProgress,
        offers: List<SubscriptionOffer>.unmodifiable(_offers),
        paywallErrorMessage: _paywallErrorMessage,
        profileId: _profileId,
        customerUserId: _customerUserId,
        activeProductId: _activeProductId,
        premiumExpiresAt: _premiumExpiresAt,
        isTestUser: _isTestUser,
      );

  bool get _isAdaptyConfigured =>
      PremiumAccessPolicy.entryPointsEnabled &&
      _adaptyPublicSdkKey.trim().isNotEmpty;

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    _loading ??= _load();
    await _loading;
  }

  Future<void> selectOffer(SubscriptionPlan plan) async {
    await ensureInitialized();
    if (_selectedOffer == plan) return;
    _selectedOffer = plan;
    await _prefs?.setString(_selectedOfferKey, plan.name);
    notifyListeners();
  }

  Future<void> refreshOffers() async {
    await ensureInitialized();
    if (!_isAdaptyConfigured) return;

    _offersLoading = true;
    _paywallErrorMessage = null;
    notifyListeners();

    try {
      final paywall = await _adapty.getPaywall(
        placementId: _adaptyPaywallPlacementId,
        fetchPolicy: AdaptyPaywallFetchPolicy.returnCacheDataElseLoad,
        loadTimeout: const Duration(seconds: 8),
      );
      _loadedPaywall = paywall;
      final products = await _adapty.getPaywallProducts(paywall: paywall);
      _productsByPlan = _mapProductsByPlan(products);
      _offers = _buildOffers(products);
      _ensureSelectedOfferAvailable();
    } on AdaptyError catch (error) {
      _loadedPaywall = null;
      _paywallErrorMessage = error.message;
    } catch (error) {
      _loadedPaywall = null;
      _paywallErrorMessage = error.toString();
    } finally {
      _offersLoading = false;
      notifyListeners();
    }
  }

  Future<void> logPaywallShown() async {
    await ensureInitialized();
    if (!_isAdaptyConfigured) return;
    final paywall = _loadedPaywall;
    if (paywall == null) return;

    try {
      await _adapty.logShowPaywall(paywall: paywall);
    } on AdaptyError catch (error) {
      _paywallErrorMessage = error.message;
      notifyListeners();
    } catch (error) {
      _paywallErrorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<void> syncCustomerSession({
    String? customerUserId,
    String? email,
    String? displayName,
  }) async {
    await ensureInitialized();
    if (!_isAdaptyConfigured) return;

    final normalizedId = customerUserId?.trim();
    final targetId =
        (normalizedId != null && normalizedId.isNotEmpty) ? normalizedId : null;

    try {
      if (targetId == null) {
        if (_customerUserId != null && _customerUserId!.isNotEmpty) {
          await _adapty.logout();
          _customerUserId = null;
          await _prefs?.remove(_adaptyCustomerUserIdKey);
        }
      } else if (_customerUserId != targetId) {
        await _adapty.identify(targetId);
        _customerUserId = targetId;
        await _prefs?.setString(_adaptyCustomerUserIdKey, targetId);
      }

      final hasProfileFields = (email?.trim().isNotEmpty ?? false) ||
          (displayName?.trim().isNotEmpty ?? false);
      if (hasProfileFields) {
        final builder = AdaptyProfileParametersBuilder();
        if (email != null && email.trim().isNotEmpty) {
          builder.setEmail(email.trim());
        }
        if (displayName != null && displayName.trim().isNotEmpty) {
          final parts = displayName.trim().split(RegExp(r'\s+'));
          if (parts.isNotEmpty) {
            builder.setFirstName(parts.first);
          }
          if (parts.length > 1) {
            builder.setLastName(parts.sublist(1).join(' '));
          }
        }
        await _adapty.updateProfile(builder.build());
      }

      await _refreshProfileFromAdapty();
    } on AdaptyError catch (error) {
      _paywallErrorMessage = error.message;
      notifyListeners();
    } catch (error) {
      _paywallErrorMessage = error.toString();
      notifyListeners();
    }
  }

  Future<void> recordCheckoutVisit() async {
    await ensureInitialized();
    _checkoutVisitCount += 1;
    _lastCheckoutVisitAt = DateTime.now();
    await _prefs?.setInt(_checkoutVisitCountKey, _checkoutVisitCount);
    await _prefs?.setString(
      _lastCheckoutVisitAtKey,
      _lastCheckoutVisitAt!.toIso8601String(),
    );
    notifyListeners();
  }

  Future<void> recordRestoreRequest() async {
    await ensureInitialized();
    _restoreRequestCount += 1;
    _lastRestoreRequestedAt = DateTime.now();
    await _prefs?.setInt(_restoreRequestCountKey, _restoreRequestCount);
    await _prefs?.setString(
      _lastRestoreRequestedAtKey,
      _lastRestoreRequestedAt!.toIso8601String(),
    );
    notifyListeners();
  }

  Future<SubscriptionActionResult> purchaseSelectedOffer() async {
    await ensureInitialized();
    await recordCheckoutVisit();

    if (!_isAdaptyConfigured) {
      return SubscriptionActionResult(
        status: kReleaseMode
            ? SubscriptionActionStatus.unavailable
            : SubscriptionActionStatus.previewOnly,
        message: kReleaseMode
            ? 'Billing is not configured for this release build.'
            : _currentL10n().adaptyConfigurePurchasesMessage,
      );
    }

    final product = _productsByPlan[_selectedOffer];
    if (product == null) {
      return SubscriptionActionResult(
        status: SubscriptionActionStatus.unavailable,
        message: _currentL10n().offerUnavailableMessage,
      );
    }

    _purchaseInProgress = true;
    notifyListeners();

    try {
      final result = await _adapty.makePurchase(product: product);
      switch (result) {
        case AdaptyPurchaseResultSuccess(profile: final profile):
          await _applyAdaptyProfile(profile);
          return SubscriptionActionResult(
            status: SubscriptionActionStatus.success,
            message: _currentL10n().premiumAccessUpdated,
          );
        case AdaptyPurchaseResultPending():
          return SubscriptionActionResult(
            status: SubscriptionActionStatus.pending,
            message: _currentL10n().purchasePending,
          );
        case AdaptyPurchaseResultUserCancelled():
          return SubscriptionActionResult(
            status: SubscriptionActionStatus.cancelled,
            message: _currentL10n().purchaseCancelled,
          );
      }
    } on AdaptyError catch (error) {
      _paywallErrorMessage = error.message;
      return SubscriptionActionResult(
        status: SubscriptionActionStatus.failed,
        message: error.message,
      );
    } catch (error) {
      _paywallErrorMessage = error.toString();
      return SubscriptionActionResult(
        status: SubscriptionActionStatus.failed,
        message: _currentL10n().purchaseFailed(error.toString()),
      );
    } finally {
      _purchaseInProgress = false;
      notifyListeners();
    }
  }

  Future<SubscriptionActionResult> restorePurchases() async {
    await ensureInitialized();
    await recordRestoreRequest();

    if (!_isAdaptyConfigured) {
      return SubscriptionActionResult(
        status: kReleaseMode
            ? SubscriptionActionStatus.unavailable
            : SubscriptionActionStatus.previewOnly,
        message: kReleaseMode
            ? 'Billing is not configured for this release build.'
            : _currentL10n().adaptyConfigureRestoreMessage,
      );
    }

    _restoreInProgress = true;
    notifyListeners();

    try {
      final profile = await _adapty.restorePurchases();
      await _applyAdaptyProfile(profile);
      if (snapshot.hasPremium) {
        return SubscriptionActionResult(
          status: SubscriptionActionStatus.success,
          message: _currentL10n().purchasesRestored,
        );
      }
      return SubscriptionActionResult(
        status: SubscriptionActionStatus.unavailable,
        message: _currentL10n().noActivePurchasesToRestore,
      );
    } on AdaptyError catch (error) {
      _paywallErrorMessage = error.message;
      return SubscriptionActionResult(
        status: SubscriptionActionStatus.failed,
        message: error.message,
      );
    } catch (error) {
      _paywallErrorMessage = error.toString();
      return SubscriptionActionResult(
        status: SubscriptionActionStatus.failed,
        message: _currentL10n().restoreFailed(error.toString()),
      );
    } finally {
      _restoreInProgress = false;
      notifyListeners();
    }
  }

  @visibleForTesting
  Future<void> resetForTesting() => clearLocalState();

  Future<void> clearLocalState() async {
    _profileSubscription?.cancel();
    _profileSubscription = null;
    _prefs = await SharedPreferences.getInstance();
    await Future.wait([
      _prefs!.remove(_currentPlanKey),
      _prefs!.remove(_selectedOfferKey),
      _prefs!.remove(_lastRestoreRequestedAtKey),
      _prefs!.remove(_lastCheckoutVisitAtKey),
      _prefs!.remove(_restoreRequestCountKey),
      _prefs!.remove(_checkoutVisitCountKey),
      _prefs!.remove(_adaptyCustomerUserIdKey),
    ]);
    _initialized = false;
    _loading = null;
    _adaptyListenersAttached = false;
    _currentPlan = SubscriptionPlan.free;
    _selectedOffer = SubscriptionPlan.yearly;
    _lastRestoreRequestedAt = null;
    _lastCheckoutVisitAt = null;
    _restoreRequestCount = 0;
    _checkoutVisitCount = 0;
    _offersLoading = false;
    _purchaseInProgress = false;
    _restoreInProgress = false;
    _paywallErrorMessage = null;
    _profileId = null;
    _customerUserId = null;
    _activeProductId = null;
    _premiumExpiresAt = null;
    _isTestUser = false;
    _offers = const <SubscriptionOffer>[];
    _productsByPlan = <SubscriptionPlan, AdaptyPaywallProduct>{};
    _loadedPaywall = null;
    notifyListeners();
  }

  @visibleForTesting
  Future<void> seedCurrentPlanForTesting(
    SubscriptionPlan plan, {
    DateTime? premiumExpiresAt,
    String? activeProductId,
  }) async {
    await ensureInitialized();
    _currentPlan = plan;
    _activeProductId = plan == SubscriptionPlan.free
        ? null
        : activeProductId ?? 'test_${plan.name}';
    _premiumExpiresAt = plan == SubscriptionPlan.free ? null : premiumExpiresAt;
    await _prefs?.setString(_currentPlanKey, _currentPlan.name);
    notifyListeners();
  }

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    _currentPlan = _planFromName(
      _prefs?.getString(_currentPlanKey),
      fallback: SubscriptionPlan.free,
    );
    _selectedOffer = _planFromName(
      _prefs?.getString(_selectedOfferKey),
      fallback: SubscriptionPlan.yearly,
    );
    _lastRestoreRequestedAt =
        DateTime.tryParse(_prefs?.getString(_lastRestoreRequestedAtKey) ?? '');
    _lastCheckoutVisitAt =
        DateTime.tryParse(_prefs?.getString(_lastCheckoutVisitAtKey) ?? '');
    _restoreRequestCount = _prefs?.getInt(_restoreRequestCountKey) ?? 0;
    _checkoutVisitCount = _prefs?.getInt(_checkoutVisitCountKey) ?? 0;
    _customerUserId = _prefs?.getString(_adaptyCustomerUserIdKey);

    if (_isAdaptyConfigured) {
      await _initializeAdapty();
    }

    _initialized = true;
    _loading = null;
    notifyListeners();
  }

  Future<void> _initializeAdapty() async {
    if (!_adaptyListenersAttached) {
      _profileSubscription = _adapty.didUpdateProfileStream.listen(
        (profile) => _applyAdaptyProfile(profile),
      );
      _adaptyListenersAttached = true;
    }

    try {
      var isActivated = false;
      if (kDebugMode) {
        isActivated = await _adapty.isActivated();
      }

      if (isActivated) {
        _adapty.setupAfterHotRestart();
      } else {
        final configuration =
            AdaptyConfiguration(apiKey: _adaptyPublicSdkKey.trim())
              ..withObserverMode(false)
              ..withActivateUI(false)
              ..withIpAddressCollectionDisabled(true)
              ..withAppleIdfaCollectionDisabled(false)
              ..withGoogleAdvertisingIdCollectionDisabled(true)
              ..withGoogleEnablePendingPrepaidPlans(false);
        if (kDebugMode) {
          configuration.withLogLevel(AdaptyLogLevel.debug);
        }
        await _adapty.activate(configuration: configuration);
      }

      await _refreshProfileFromAdapty();
      await refreshOffers();
    } on AdaptyError catch (error) {
      _paywallErrorMessage = error.message;
    } catch (error) {
      _paywallErrorMessage = error.toString();
    }
  }

  Future<void> _refreshProfileFromAdapty() async {
    if (!_isAdaptyConfigured) return;
    try {
      final profile = await _adapty.getProfile();
      await _applyAdaptyProfile(profile);
    } on AdaptyError catch (error) {
      _paywallErrorMessage = error.message;
    } catch (error) {
      _paywallErrorMessage = error.toString();
    }
  }

  Future<void> _applyAdaptyProfile(AdaptyProfile profile) async {
    _profileId = profile.profileId;
    _customerUserId = profile.customerUserId ?? _customerUserId;
    _isTestUser = profile.isTestUser;

    final accessLevel = profile.accessLevels[_adaptyPremiumAccessLevelId];
    final hasPremium = accessLevel?.isActive ?? false;

    _activeProductId = hasPremium ? accessLevel?.vendorProductId : null;
    _premiumExpiresAt = hasPremium ? accessLevel?.expiresAt : null;
    _currentPlan = hasPremium
        ? _planFromProductId(accessLevel?.vendorProductId) ??
            SubscriptionPlan.yearly
        : SubscriptionPlan.free;

    await _prefs?.setString(_currentPlanKey, _currentPlan.name);
    if (_customerUserId != null && _customerUserId!.trim().isNotEmpty) {
      await _prefs?.setString(_adaptyCustomerUserIdKey, _customerUserId!);
    } else {
      await _prefs?.remove(_adaptyCustomerUserIdKey);
    }
    notifyListeners();
  }

  void _ensureSelectedOfferAvailable() {
    if (_offers.isEmpty) return;
    if (_productsByPlan.containsKey(_selectedOffer)) return;
    _selectedOffer = _offers.first.plan;
    _prefs?.setString(_selectedOfferKey, _selectedOffer.name);
  }

  Map<SubscriptionPlan, AdaptyPaywallProduct> _mapProductsByPlan(
    List<AdaptyPaywallProduct> products,
  ) {
    final mapped = <SubscriptionPlan, AdaptyPaywallProduct>{};
    for (final product in products) {
      final plan = _planFromProduct(product);
      if (plan == null || plan == SubscriptionPlan.free) {
        continue;
      }
      mapped[plan] = product;
    }
    return mapped;
  }

  List<SubscriptionOffer> _buildOffers(List<AdaptyPaywallProduct> products) {
    final offers = <SubscriptionOffer>[];
    final orderedPlans = <SubscriptionPlan>[
      SubscriptionPlan.weekly,
      SubscriptionPlan.yearly,
      SubscriptionPlan.monthly,
    ];
    final mapped = _mapProductsByPlan(products);

    for (final plan in orderedPlans) {
      final product = mapped[plan];
      if (product == null) continue;
      offers.add(
        SubscriptionOffer(
          plan: plan,
          vendorProductId: product.vendorProductId,
          title: _labelFor(plan),
          priceLabel: product.price.localizedString ??
              _fallbackPriceLabel(
                  product.price.amount, product.price.currencyCode),
          detailLabel: _detailLabelForProduct(product),
          introLabel: _introLabelForProduct(product),
        ),
      );
    }

    return offers;
  }

  SubscriptionPlan? _planFromProduct(AdaptyPaywallProduct product) {
    final subscription = product.subscription;
    if (subscription != null) {
      final period = subscription.period;
      switch (period.unit) {
        case AdaptyPeriodUnit.week:
          if (period.numberOfUnits == 1) return SubscriptionPlan.weekly;
          break;
        case AdaptyPeriodUnit.month:
          if (period.numberOfUnits == 1) return SubscriptionPlan.monthly;
          break;
        case AdaptyPeriodUnit.year:
          if (period.numberOfUnits == 1) return SubscriptionPlan.yearly;
          break;
        case AdaptyPeriodUnit.day:
        case AdaptyPeriodUnit.unknown:
          break;
      }
    }

    return _planFromProductId(product.vendorProductId) ??
        _planFromText(product.localizedTitle);
  }

  SubscriptionPlan? _planFromProductId(String? productId) {
    final value = productId?.toLowerCase() ?? '';
    if (value.contains('week')) return SubscriptionPlan.weekly;
    if (value.contains('month')) return SubscriptionPlan.monthly;
    if (value.contains('year') || value.contains('annual')) {
      return SubscriptionPlan.yearly;
    }
    return null;
  }

  SubscriptionPlan? _planFromText(String? raw) {
    final value = raw?.toLowerCase() ?? '';
    if (value.contains('week')) return SubscriptionPlan.weekly;
    if (value.contains('month')) return SubscriptionPlan.monthly;
    if (value.contains('year') || value.contains('annual')) {
      return SubscriptionPlan.yearly;
    }
    return null;
  }

  String _detailLabelForProduct(AdaptyPaywallProduct product) {
    final l10n = _currentL10n();
    final subscription = product.subscription;
    if (subscription == null) {
      return l10n.oneTimePurchase;
    }
    final localizedPeriod = subscription.localizedPeriod?.trim();
    if (localizedPeriod != null && localizedPeriod.isNotEmpty) {
      return l10n.renewsEvery(localizedPeriod);
    }
    return l10n.renewsEvery(_periodLabel(subscription.period));
  }

  String? _introLabelForProduct(AdaptyPaywallProduct product) {
    final l10n = _currentL10n();
    final offer = product.subscription?.offer;
    if (offer == null || offer.phases.isEmpty) return null;
    final phase = offer.phases.first;
    switch (phase.paymentMode) {
      case AdaptyPaymentMode.freeTrial:
        final periods = phase.localizedNumberOfPeriods?.trim();
        final period = phase.localizedSubscriptionPeriod?.trim();
        if (periods != null &&
            periods.isNotEmpty &&
            period != null &&
            period.isNotEmpty) {
          return l10n.freeTrialLabel(periods, period);
        }
        return l10n.freeTrialAvailable;
      case AdaptyPaymentMode.payAsYouGo:
      case AdaptyPaymentMode.payUpFront:
        final price = phase.price.localizedString?.trim();
        if (price != null && price.isNotEmpty) {
          return l10n.introOfferFrom(price);
        }
        return l10n.introOfferAvailable;
      case AdaptyPaymentMode.unknown:
        return l10n.specialOfferAvailable;
    }
  }
}

SubscriptionPlan _planFromName(
  String? value, {
  required SubscriptionPlan fallback,
}) {
  for (final plan in SubscriptionPlan.values) {
    if (plan.name == value) return plan;
  }
  return fallback;
}

String _labelFor(SubscriptionPlan plan) {
  final l10n = _currentL10n();
  switch (plan) {
    case SubscriptionPlan.free:
      return l10n.free;
    case SubscriptionPlan.weekly:
      return l10n.weeklyPlanTitle;
    case SubscriptionPlan.monthly:
      return l10n.monthlyPlanTitle;
    case SubscriptionPlan.yearly:
      return l10n.yearlyPlanTitle;
  }
}

String _periodLabel(AdaptySubscriptionPeriod period) {
  final l10n = _currentL10n();
  final unit = switch (period.unit) {
    AdaptyPeriodUnit.week => l10n.periodWeek,
    AdaptyPeriodUnit.month => l10n.periodMonth,
    AdaptyPeriodUnit.year => l10n.periodYear,
    AdaptyPeriodUnit.day => l10n.periodDay,
    AdaptyPeriodUnit.unknown => l10n.periodOther,
  };
  if (period.numberOfUnits <= 1) return unit;
  final localeCode = LocaleController.instance.locale.languageCode;
  final suffix = localeCode == 'en' ? 's' : '';
  return '${period.numberOfUnits} $unit$suffix';
}

String _fallbackPriceLabel(double amount, String? currencyCode) {
  final resolvedCode = currencyCode?.trim();
  if (resolvedCode == null || resolvedCode.isEmpty) {
    return amount.toStringAsFixed(2);
  }
  return '$resolvedCode ${amount.toStringAsFixed(2)}';
}

String _relativeDate(DateTime date) {
  final l10n = _currentL10n();
  final now = DateTime.now();
  final difference = now.difference(date);
  if (difference.inMinutes < 1) return l10n.relativeJustNow;
  if (difference.inHours < 1) {
    return l10n.relativeMinutesAgo(difference.inMinutes);
  }
  if (difference.inDays < 1) return l10n.relativeHoursAgo(difference.inHours);
  if (difference.inDays == 1) return l10n.relativeOneDayAgo;
  return l10n.relativeDaysAgo(difference.inDays);
}

String _dateLabel(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

AppLocalizations _currentL10n() {
  return appLocalizationsForLocale(LocaleController.instance.locale);
}
