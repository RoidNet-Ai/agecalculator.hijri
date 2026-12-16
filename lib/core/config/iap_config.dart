/// In-app purchase configuration (RevenueCat).
///
/// One non-consumable: "Remove ads". The store product is
/// [removeAdsId] ($2.99 US, regional prices and the price set in the stores, never in code).
/// Prices and the product itself are read from the RevenueCat offering at
/// runtime, so ids and prices can change without an app update.
///
/// RevenueCat public SDK keys are NOT stored in the repo. Pass them at build
/// time: --dart-define=RC_ANDROID_KEY=... --dart-define=RC_IOS_KEY=...
/// Without a key purchases are simply unavailable and ads show as normal.
class IAPConfig {
  static const String removeAdsId = 'com.roidnet.agecalculator.remove_ads';
  static const String proLifetimeId = 'com.roidnet.agecalculator.pro_lifetime';

  /// Real discount product shown when the first paywall is closed
  /// (owner rule). Must exist in both stores + the RevenueCat offering
  /// at a lower price than [proLifetimeId]; until it does, the discount
  /// sheet simply does not show (never a fake price).
  static const String proLifetimeDiscountId =
      'com.roidnet.agecalculator.pro_lifetime_discount';

  /// Entitlements: "remove_ads" holds the remove_ads products, "pro" holds
  /// pro_lifetime. Both turn ads off in this app.
  static const String entitlement = 'pro';
  static const String removeAdsEntitlement = 'remove_ads';

  static const String androidKey = String.fromEnvironment(
    'RC_ANDROID_KEY',
    defaultValue: '',
  );
  static const String iosKey = String.fromEnvironment(
    'RC_IOS_KEY',
    defaultValue: '',
  );

  /// Paywall is offered once, after this many calculations.
  static const int paywallAfterCalculations = 3;
}
