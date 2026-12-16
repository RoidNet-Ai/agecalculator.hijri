import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../purchases/purchase_service.dart';

/// "No ads for 24 hours" earned by watching a rewarded ad. Pro (paid)
/// removes ads forever and always wins. Every ad format checks
/// [adsHidden] before loading or showing.
class AdFree {
  AdFree._();

  static const _key = 'ad_free_until_ms';

  /// True while the rewarded 24 hours are running.
  static final ValueNotifier<bool> rewardedActive = ValueNotifier(false);

  static bool get adsHidden =>
      PurchaseService.instance.isPro.value || rewardedActive.value;

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final until = prefs.getInt(_key) ?? 0;
      rewardedActive.value =
          until > DateTime.now().millisecondsSinceEpoch;
    } catch (_) {
      rewardedActive.value = false;
    }
  }

  static Future<void> grant24Hours() async {
    final until = DateTime.now()
        .add(const Duration(hours: 24))
        .millisecondsSinceEpoch;
    rewardedActive.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, until);
    } catch (_) {
      // Session-only grant still counts.
    }
  }
}
