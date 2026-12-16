import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/iap_config.dart';

/// Wraps RevenueCat. Everything is best effort: when no key is configured,
/// the SDK is missing (tests) or the network fails, [isPro] stays false and
/// the app works as the free version.
class PurchaseService {
  PurchaseService._();
  static final PurchaseService instance = PurchaseService._();

  /// True when the "pro" entitlement is active (ads removed).
  final ValueNotifier<bool> isPro = ValueNotifier(false);
  bool _configured = false;
  bool get available => _configured;

  Future<void> init() async {
    final key = Platform.isIOS ? IAPConfig.iosKey : IAPConfig.androidKey;
    if (key.isEmpty) return;
    try {
      await Purchases.configure(PurchasesConfiguration(key));
      _configured = true;
      Purchases.addCustomerInfoUpdateListener(_apply);
      _apply(await Purchases.getCustomerInfo());
    } catch (e) {
      debugPrint('Purchases init skipped: $e');
    }
  }

  void _apply(CustomerInfo info) {
    final active = info.entitlements.active;
    isPro.value =
        active.containsKey(IAPConfig.entitlement) ||
        active.containsKey(IAPConfig.removeAdsEntitlement) ||
        info.allPurchasedProductIdentifiers.contains(IAPConfig.removeAdsId);
  }

  /// The package to sell, from the current offering. Prefers the lifetime
  /// package whose id is [IAPConfig.proLifetimeId], then the lifetime package,
  /// then a package whose product id is [IAPConfig.removeAdsId],
  /// then the first one. Null when offerings are unavailable.
  Future<Package?> removeAdsPackage() async {
    if (!_configured) return null;
    try {
      final current = (await Purchases.getOfferings()).current;
      if (current == null) return null;
      for (final p in current.availablePackages) {
        if (p.storeProduct.identifier == IAPConfig.proLifetimeId) return p;
      }
      if (current.lifetime != null) return current.lifetime;
      for (final p in current.availablePackages) {
        if (p.storeProduct.identifier.contains('remove_ads')) return p;
      }
      return current.availablePackages.isEmpty
          ? null
          : current.availablePackages.first;
    } catch (e) {
      debugPrint('Offerings unavailable: $e');
      return null;
    }
  }

  /// The real discount package from any offering (product id contains
  /// 'discount'), or null when the stores/RevenueCat have none yet.
  Future<Package?> discountPackage() async {
    if (!_configured) return null;
    try {
      final offerings = await Purchases.getOfferings();
      for (final offering in offerings.all.values) {
        for (final p in offering.availablePackages) {
          if (p.storeProduct.identifier ==
                  IAPConfig.proLifetimeDiscountId ||
              p.storeProduct.identifier.contains('discount')) {
            return p;
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('Discount offering unavailable: $e');
      return null;
    }
  }

  /// Returns true when the purchase finished and pro is active.
  Future<bool> buy(Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _apply(result.customerInfo);
      return isPro.value;
    } catch (e) {
      // User cancelled or the store failed: stay free.
      debugPrint('Purchase not completed: $e');
      return false;
    }
  }

  Future<bool> restore() async {
    if (!_configured) return false;
    try {
      _apply(await Purchases.restorePurchases());
    } catch (e) {
      debugPrint('Restore failed: $e');
    }
    return isPro.value;
  }

  // ---- paywall timing -------------------------------------------------

  static const _countKey = 'calc_count';
  static const _shownKey = 'paywall_shown';

  /// Counts one calculation. Returns true exactly once: on the calculation
  /// that reaches the threshold, when the user is not pro and purchases work.
  Future<bool> countCalculation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final n = (prefs.getInt(_countKey) ?? 0) + 1;
      await prefs.setInt(_countKey, n);
      if (n < IAPConfig.paywallAfterCalculations) return false;
      if (prefs.getBool(_shownKey) ?? false) return false;
      if (isPro.value || !_configured) return false;
      await prefs.setBool(_shownKey, true);
      return true;
    } catch (_) {
      return false;
    }
  }
}
