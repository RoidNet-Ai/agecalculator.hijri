import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// AdMob configuration: all five formats (banner, interstitial, rewarded,
/// native, app-open) with the real unit ids from his AdMob file
/// (6 Dec 2026). Debug/profile builds use Google's public sample ids so
/// development never serves or clicks real ads; release uses the real ids.
/// The AdMob app ids live in the Android manifest placeholders
/// (android/app/build.gradle.kts) and ios/Flutter/*.xcconfig.
class AdConfig {
  /// True when iOS tracking permission was not granted: request non-personalized ads.
  static bool nonPersonalized = true;

  static bool get adsEnabled => isConfigured;

  static const _real = <String, List<String>>{
    // format: [android, ios]
    'banner': [
      'ca-app-pub-1953373847953177/2338713015',
      'ca-app-pub-1953373847953177/4812348482',
    ],
    'interstitial': [
      'ca-app-pub-1953373847953177/8507042253',
      'ca-app-pub-1953373847953177/7246940135',
    ],
    'rewarded': [
      'ca-app-pub-1953373847953177/6305878184',
      'ca-app-pub-1953373847953177/9085626751',
    ],
    'native': [
      'ca-app-pub-1953373847953177/3254715577',
      'ca-app-pub-1953373847953177/7602997509',
    ],
    'appOpen': [
      'ca-app-pub-1953373847953177/1222293652',
      'ca-app-pub-1953373847953177/7772545085',
    ],
  };

  // Google sample ids (public, for testing only).
  static const _test = <String, List<String>>{
    'banner': [
      'ca-app-pub-3940256099942544/6300978111',
      'ca-app-pub-3940256099942544/2934735716',
    ],
    'interstitial': [
      'ca-app-pub-3940256099942544/1033173712',
      'ca-app-pub-3940256099942544/4411468910',
    ],
    'rewarded': [
      'ca-app-pub-3940256099942544/5224354917',
      'ca-app-pub-3940256099942544/1712485313',
    ],
    'native': [
      'ca-app-pub-3940256099942544/2247696110',
      'ca-app-pub-3940256099942544/3986624511',
    ],
    'appOpen': [
      'ca-app-pub-3940256099942544/9257395921',
      'ca-app-pub-3940256099942544/5575463023',
    ],
  };

  /// Google's public sample units are for proof builds only:
  /// `--dart-define=ADMOB_PROOF=true`. Both terms are compile-time constants,
  /// so a release build cannot reach them, and a plain debug build shows no
  /// ads at all rather than real ones.
  static const bool proofMode =
      bool.fromEnvironment('ADMOB_PROOF') && !kReleaseMode;

  static String _unit(String format) {
    if (kReleaseMode) return _real[format]![Platform.isIOS ? 1 : 0];
    if (proofMode) return _test[format]![Platform.isIOS ? 1 : 0];
    return '';
  }

  static String get bannerUnitId => _unit('banner');
  static String get interstitialUnitId => _unit('interstitial');
  static String get rewardedUnitId => _unit('rewarded');
  static String get nativeUnitId => _unit('native');
  static String get appOpenUnitId => _unit('appOpen');

  static const String maxAdContentRating = 'G';

  /// Set true once the Mobile Ads SDK finished initialising (see main.dart).
  static final ValueNotifier<bool> ready = ValueNotifier(false);
  /// True only when a real unit id is configured for this build. There is no
  /// test-id fallback: without a real unit the app shows no ads at all.
  static bool get isConfigured => bannerUnitId.isNotEmpty;

}
