/// Subscription placeholders for a future RevenueCat integration.
///
/// Payments are intentionally NOT wired: no SDK, no keys, no entitlements
/// checks. Product ids live here so wiring a paywall later is a
/// one-file change.
class IAPConfig {
  static const String monthlyId = 'agecalculator.hijri.monthly';
  static const String yearlyId = 'agecalculator.hijri.yearly';

  static const Set<String> allProductIds = {monthlyId, yearlyId};

  static const String premiumStatusKey = 'is_premium';

  /// Until payments are wired by the owner, every feature is free.
  static const bool paymentsEnabled = false;
}
