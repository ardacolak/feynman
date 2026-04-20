class PremiumAccessPolicy {
  PremiumAccessPolicy._();

  static const bool locksEnabled = bool.fromEnvironment(
    'FEYNMAN_PREMIUM_LOCKS_ENABLED',
    defaultValue: false,
  );

  static const bool _entryPointsRequested = bool.fromEnvironment(
    'FEYNMAN_PREMIUM_ENTRY_POINTS_ENABLED',
    defaultValue: true,
  );

  static bool get entryPointsEnabled => locksEnabled && _entryPointsRequested;

  static bool get unlocksAllFeatures => !locksEnabled;
}
