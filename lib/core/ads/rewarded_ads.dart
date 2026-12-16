import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import 'ad_free.dart';
import 'fullscreen_ads.dart';

/// One rewarded ad: watch it, get 24 hours with no ads ([AdFree]).
/// Resolves true only when the reward was earned. Never throws: no
/// consent, no fill, no network or a dismissed ad all resolve false.
class RewardedAds {
  RewardedAds._();

  static Future<bool> show() async {
    if (!AdConfig.adsEnabled || AdFree.adsHidden) return false;
    if (!AdConfig.ready.value) {
      // Consent/ATT/init may still be running at first tap; give it a
      // short window, then fail closed rather than hanging.
      final ready = Completer<void>();
      void listener() {
        if (AdConfig.ready.value && !ready.isCompleted) ready.complete();
      }

      AdConfig.ready.addListener(listener);
      try {
        await ready.future.timeout(const Duration(seconds: 10));
      } catch (_) {
        return false;
      } finally {
        AdConfig.ready.removeListener(listener);
      }
      if (!AdConfig.ready.value) return false;
    }
    final done = Completer<bool>();
    var earned = false;
    void finish(bool value) {
      if (!done.isCompleted) done.complete(value);
    }

    try {
      await RewardedAd.load(
        adUnitId: AdConfig.rewardedUnitId,
        request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            debugPrint('ADS: rewarded loaded');
            FullScreenAds.noteFullscreen(showing: true);
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdShowedFullScreenContent: (_) =>
                  debugPrint('ADS: rewarded shown'),
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                FullScreenAds.noteFullscreen(showing: false);
                debugPrint('ADS: rewarded dismissed earned=$earned');
                finish(earned);
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                debugPrint(
                  'ADS: rewarded show failed ${error.code} ${error.message}',
                );
                ad.dispose();
                FullScreenAds.noteFullscreen(showing: false);
                finish(false);
              },
            );
            ad.show(
              onUserEarnedReward: (_, _) {
                earned = true;
                debugPrint('ADS: rewarded earned');
              },
            );
          },
          onAdFailedToLoad: (error) {
            debugPrint(
              'ADS: rewarded load failed ${error.code} ${error.message}',
            );
            finish(false);
          },
        ),
      );
    } catch (e) {
      debugPrint('ADS: rewarded threw $e');
      finish(false);
    }
    final ok = await done.future;
    if (ok) await AdFree.grant24Hours();
    return ok;
  }
}
