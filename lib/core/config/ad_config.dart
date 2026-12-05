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

  static const bool adsEnabled = false; // OFF until the owner confirms his own AdMob IDs

  static const String _bannerAndroidReal =
      'ca-app-pub-1953373847953177/2338713015';
  static const String _bannerIosReal = 'ca-app-pub-1953373847953177/4812348482';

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
