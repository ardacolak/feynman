import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/l10n/app_localizations.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

class GenerationAccessSnapshot {
  final bool hasPremium;
  final bool premiumLocksEnabled;
  final int freeDailyGenerationLimit;
  final int freeGenerationsUsedToday;
  final DateTime cycleDate;

  const GenerationAccessSnapshot({
    required this.hasPremium,
    required this.premiumLocksEnabled,
    required this.freeDailyGenerationLimit,
    required this.freeGenerationsUsedToday,
    required this.cycleDate,
  });

  bool get hasUnlimitedAccess => hasPremium || !premiumLocksEnabled;

  int get remainingFreeGenerations {
    if (hasUnlimitedAccess) return freeDailyGenerationLimit;
    return math.max(0, freeDailyGenerationLimit - freeGenerationsUsedToday);
  }

  String get summaryLabel {
    final l10n = _currentL10n();
    if (hasPremium) {
      return l10n.premiumActiveSummary;
    }
    if (!premiumLocksEnabled) {
      return l10n.unlimitedGenerationAvailable;
    }
    return l10n.freePlanSummaryLabel(
      remainingFreeGenerations,
      freeDailyGenerationLimit,
    );
  }
}

class GenerationAccessDecision {
  final bool allowed;
  final bool shouldShowPaywall;
  final String title;
  final String message;

  const GenerationAccessDecision({
    required this.allowed,
    required this.shouldShowPaywall,
    required this.title,
    required this.message,
  });
}

class GenerationAccessService extends ChangeNotifier {
  GenerationAccessService._() {
    SubscriptionService.instance.addListener(_handleSubscriptionChanged);
  }

  static final GenerationAccessService instance = GenerationAccessService._();

  static const int _freeDailyGenerationLimit = 2;
  static const String _cycleDateKey = 'generation_access.cycle_date';
  static const String _freeUsedKey = 'generation_access.free_used';

  SharedPreferences? _prefs;
  UserScopedPreferences? _scopedPrefs;
  Future<void>? _loading;
  bool _initialized = false;
  DateTime _cycleDate = _today();
  int _freeGenerationsUsedToday = 0;

  GenerationAccessSnapshot get snapshot => GenerationAccessSnapshot(
        hasPremium: SubscriptionService.instance.snapshot.hasPremium,
        premiumLocksEnabled: PremiumAccessPolicy.locksEnabled &&
            !PremiumAccessPolicy.unlocksAllFeatures,
        freeDailyGenerationLimit: _freeDailyGenerationLimit,
        freeGenerationsUsedToday: _freeGenerationsUsedToday,
        cycleDate: _cycleDate,
      );

  Future<void> ensureInitialized() async {
    if (_initialized) {
      await _resetCycleIfNeeded();
      return;
    }
    _loading ??= _load();
    await _loading;
  }

  bool isPremiumOnlyInput(GenerationInputType inputType) {
    if (PremiumAccessPolicy.unlocksAllFeatures) return false;
    switch (inputType) {
      case GenerationInputType.pdf:
      case GenerationInputType.youtube:
      case GenerationInputType.uploadedAudio:
      case GenerationInputType.recordedAudio:
        return true;
      case GenerationInputType.text:
      case GenerationInputType.capturedTextImage:
        return false;
    }
  }

  bool countsTowardFreeLimit(GenerationInputType inputType) {
    if (PremiumAccessPolicy.unlocksAllFeatures) return false;
    switch (inputType) {
      case GenerationInputType.text:
      case GenerationInputType.capturedTextImage:
        return true;
      case GenerationInputType.pdf:
      case GenerationInputType.youtube:
      case GenerationInputType.uploadedAudio:
      case GenerationInputType.recordedAudio:
        return false;
    }
  }

  String labelForInput(GenerationInputType inputType) {
    final l10n = _currentL10n();
    switch (inputType) {
      case GenerationInputType.text:
        return l10n.customText;
      case GenerationInputType.pdf:
        return l10n.pdfBookOrDocument;
      case GenerationInputType.youtube:
        return l10n.youtubeVideo;
      case GenerationInputType.uploadedAudio:
        return l10n.uploadAudio;
      case GenerationInputType.recordedAudio:
        return l10n.recordAudio;
      case GenerationInputType.capturedTextImage:
        return l10n.captureTextOrImage;
    }
  }

  Future<GenerationAccessDecision> evaluateGeneration(
    GenerationInputType inputType,
  ) async {
    await ensureInitialized();

    if (snapshot.hasUnlimitedAccess) {
      return GenerationAccessDecision(
        allowed: true,
        shouldShowPaywall: false,
        title: _currentL10n().generationAvailableTitle,
        message: _currentL10n().unlimitedGenerationAvailable,
      );
    }

    if (isPremiumOnlyInput(inputType)) {
      final label = labelForInput(inputType);
      return GenerationAccessDecision(
        allowed: false,
        shouldShowPaywall: true,
        title: _currentL10n().generationPremiumTitle(label),
        message: _currentL10n().generationPremiumMessage(label),
      );
    }

    if (_freeGenerationsUsedToday >= _freeDailyGenerationLimit) {
      return GenerationAccessDecision(
        allowed: false,
        shouldShowPaywall: true,
        title: _currentL10n().dailyFreeLimitReachedTitle,
        message: _currentL10n().dailyFreeLimitReachedMessage,
      );
    }

    final remaining = _freeDailyGenerationLimit - _freeGenerationsUsedToday;
    return GenerationAccessDecision(
      allowed: true,
      shouldShowPaywall: false,
      title: _currentL10n().generationAvailableTitle,
      message: _currentL10n().generationAvailableMessage(remaining),
    );
  }

  Future<void> recordSuccessfulGeneration(GenerationInputType inputType) async {
    await ensureInitialized();
    if (snapshot.hasUnlimitedAccess || !countsTowardFreeLimit(inputType)) {
      return;
    }
    _freeGenerationsUsedToday =
        math.min(_freeDailyGenerationLimit, _freeGenerationsUsedToday + 1);
    await _persistState();
    notifyListeners();
  }

  @visibleForTesting
  Future<void> resetForTesting() => clearLocalData();

  Future<void> resetScopedSession() async {
    _prefs = null;
    _scopedPrefs = null;
    _cycleDate = _today();
    _freeGenerationsUsedToday = 0;
    _initialized = false;
    _loading = null;
    notifyListeners();
  }

  Future<void> clearLocalData() async {
    _prefs = await SharedPreferences.getInstance();
    _scopedPrefs = await UserScopedPreferences.forCurrentUser(
      preferences: _prefs,
    );
    await _scopedPrefs!.remove(_cycleDateKey);
    await _scopedPrefs!.remove(_freeUsedKey);
    _cycleDate = _today();
    _freeGenerationsUsedToday = 0;
    _initialized = false;
    _loading = null;
    notifyListeners();
  }

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    _scopedPrefs = await UserScopedPreferences.forCurrentUser(
      preferences: _prefs,
    );
    final rawDate = await _scopedPrefs?.getString(_cycleDateKey);
    _cycleDate = _normalizeDay(DateTime.tryParse(rawDate ?? '') ?? _today());
    _freeGenerationsUsedToday = await _scopedPrefs?.getInt(_freeUsedKey) ?? 0;
    _initialized = true;
    _loading = null;
    await _resetCycleIfNeeded();
    notifyListeners();
  }

  void _handleSubscriptionChanged() {
    notifyListeners();
  }

  Future<void> _resetCycleIfNeeded() async {
    final today = _today();
    if (_cycleDate.year == today.year &&
        _cycleDate.month == today.month &&
        _cycleDate.day == today.day) {
      return;
    }
    _cycleDate = today;
    _freeGenerationsUsedToday = 0;
    await _persistState();
    notifyListeners();
  }

  Future<void> _persistState() async {
    await _scopedPrefs?.setString(_cycleDateKey, _cycleDate.toIso8601String());
    await _scopedPrefs?.setInt(_freeUsedKey, _freeGenerationsUsedToday);
  }
}

DateTime _today() => _normalizeDay(DateTime.now());

DateTime _normalizeDay(DateTime date) =>
    DateTime(date.year, date.month, date.day);

AppLocalizations _currentL10n() {
  return appLocalizationsForLocale(LocaleController.instance.locale);
}
