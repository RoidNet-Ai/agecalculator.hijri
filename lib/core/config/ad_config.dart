import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// AdMob configuration. Only the banner format is used by the app.
///
/// Debug and profile builds always use Google's public sample unit ids, so
/// development never serves or clicks real ads. Release builds use the real
/// ids. The AdMob app ids live in the Android manifest placeholders
/// (android/app/build.gradle.kts) and ios/Flutter/*.xcconfig.
class AdConfig {
  /// True when iOS tracking permission was not granted: request non-personalized ads.
  static bool nonPersonalized = false;

  static const bool adsEnabled = true;

  static const String _bannerAndroidReal =
      'ca-app-pub-1953373847953177/2338713015';
  static const String _bannerIosReal = 'ca-app-pub-1953373847953177/4812348482';
  // Declared from his AdMob file (6 Dec 2026). These formats are not
  // served by this app today; the IDs are recorded so nothing is lost.
  static const String interstitialAndroid =
      'ca-app-pub-1953373847953177/8507042253';
  static const String interstitialIos =
      'ca-app-pub-1953373847953177/7246940135';
  static const String rewardedAndroid =
      'ca-app-pub-1953373847953177/6305878184';
  static const String rewardedIos = 'ca-app-pub-1953373847953177/9085626751';
  static const String nativeAndroid = 'ca-app-pub-1953373847953177/3254715577';
  static const String nativeIos = 'ca-app-pub-1953373847953177/7602997509';
  static const String appOpenAndroid = 'ca-app-pub-1953373847953177/1222293652';
  static const String appOpenIos = 'ca-app-pub-1953373847953177/7772545085';

  // Google sample banner ids (public, for testing).
  static const String _bannerAndroidTest =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _bannerIosTest = 'ca-app-pub-3940256099942544/2934735716';

  static String get bannerUnitId {
    if (Platform.isIOS) return kReleaseMode ? _bannerIosReal : _bannerIosTest;
    return kReleaseMode ? _bannerAndroidReal : _bannerAndroidTest;
  }

  static const String maxAdContentRating = 'G';

  /// Set true once the Mobile Ads SDK finished initialising (see main.dart).
  static final ValueNotifier<bool> ready = ValueNotifier(false);
}
