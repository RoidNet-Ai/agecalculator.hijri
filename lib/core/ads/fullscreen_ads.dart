import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import 'ad_free.dart';

/// Interstitial and app-open ads. Preloaded once the SDK is ready, shown
/// only at natural breaks, never to Pro or during the rewarded ad-free
/// day, and never in a way that can block or crash the app.
///
/// - App-open: warm resume after a real background stay (>15 s), and once
///   shortly after cold start when already on a main tab; 4-hour expiry;
///   30 s cooldown after any other fullscreen ad closes.
/// - Interstitial: natural transition only (quiz finished, birthday
///   saved), at most once every 3 minutes, never in the first minute.
/// - One fullscreen ad at a time across formats ([noteFullscreen] is also
///   called by the rewarded path).
class FullScreenAds with WidgetsBindingObserver {
  FullScreenAds._();
  static final FullScreenAds instance = FullScreenAds._();

  /// True only on a main tab (set by the shell), so an app-open ad never
  /// lands on splash or the paywall.
  static bool Function() canShowAppOpen = () => false;

  static bool _started = false;
  static bool _showing = false;
  static DateTime? _lastDismissed;
  static DateTime? _lastInterstitialShown;
  static DateTime _runStart = DateTime.now();

  InterstitialAd? _interstitial;
  AppOpenAd? _appOpen;
  DateTime? _appOpenLoadedAt;
  bool _loadingInterstitial = false;
  bool _loadingAppOpen = false;
  int _interstitialBackoffSec = 2;
  int _appOpenBackoffSec = 2;
  DateTime? _backgroundedAt;
  bool _coldStartShown = false;

  static bool get _eligible =>
      AdConfig.adsEnabled && AdConfig.ready.value && !AdFree.adsHidden;

  static void noteFullscreen({required bool showing}) {
    _showing = showing;
    if (!showing) _lastDismissed = DateTime.now();
  }

  static bool get _cooldownOver =>
      _lastDismissed == null ||
      DateTime.now().difference(_lastDismissed!) >
          const Duration(seconds: 30);

  /// Starts preloading and the resume listener. Safe to call repeatedly;
  /// waits for consent/SDK readiness instead of racing it.
  static void start() {
    if (_started) return;
    _started = true;
    _runStart = DateTime.now();
    WidgetsBinding.instance.addObserver(instance);
    void onReady() {
      if (!AdConfig.ready.value) return;
      instance._loadInterstitial();
      instance._loadAppOpen();
      Future.delayed(const Duration(seconds: 4), instance._maybeColdStart);
    }

    AdConfig.ready.addListener(onReady);
    onReady();
  }

  void _maybeColdStart() {
    if (_coldStartShown) return;
    _coldStartShown = true;
    _showAppOpen('cold');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _backgroundedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final away = _backgroundedAt == null
          ? null
          : DateTime.now().difference(_backgroundedAt!);
      _backgroundedAt = null;
      if (away != null && away > const Duration(seconds: 15)) {
        _showAppOpen('resume');
      }
    }
  }

  AdRequest get _request =>
      AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized);

  void _loadInterstitial() {
    if (!_eligible || _interstitial != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    try {
      InterstitialAd.load(
        adUnitId: AdConfig.interstitialUnitId,
        request: _request,
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitial = ad;
            _loadingInterstitial = false;
            _interstitialBackoffSec = 2;
            debugPrint('ADS: interstitial loaded');
          },
          onAdFailedToLoad: (error) {
            _loadingInterstitial = false;
            debugPrint(
              'ADS: interstitial load failed ${error.code} ${error.message}',
            );
            final wait = _interstitialBackoffSec;
            _interstitialBackoffSec = (_interstitialBackoffSec * 2).clamp(
              2,
              64,
            );
            Future.delayed(Duration(seconds: wait), _loadInterstitial);
          },
        ),
      );
    } catch (e) {
      _loadingInterstitial = false;
      debugPrint('ADS: interstitial load threw $e');
    }
  }

  void _loadAppOpen() {
    if (!_eligible || _appOpen != null || _loadingAppOpen) return;
    _loadingAppOpen = true;
    try {
      AppOpenAd.load(
        adUnitId: AdConfig.appOpenUnitId,
        request: _request,
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
            _appOpen = ad;
            _appOpenLoadedAt = DateTime.now();
            _loadingAppOpen = false;
            _appOpenBackoffSec = 2;
            debugPrint('ADS: appopen loaded');
          },
          onAdFailedToLoad: (error) {
            _loadingAppOpen = false;
            debugPrint(
              'ADS: appopen load failed ${error.code} ${error.message}',
            );
            final wait = _appOpenBackoffSec;
            _appOpenBackoffSec = (_appOpenBackoffSec * 2).clamp(2, 64);
            Future.delayed(Duration(seconds: wait), _loadAppOpen);
          },
        ),
      );
    } catch (e) {
      _loadingAppOpen = false;
      debugPrint('ADS: appopen load threw $e');
    }
  }

  /// Shows the interstitial if every rule allows it. Call only at a
  /// natural break (quiz finished, birthday saved).
  static void maybeShowInterstitial() {
    final self = instance;
    if (!_eligible || _showing || !_cooldownOver) {
      debugPrint('ADS: interstitial skipped (gate)');
      return;
    }
    if (DateTime.now().difference(_runStart) < const Duration(seconds: 60)) {
      debugPrint('ADS: interstitial skipped (first minute)');
      return;
    }
    if (_lastInterstitialShown != null &&
        DateTime.now().difference(_lastInterstitialShown!) <
            const Duration(minutes: 3)) {
      debugPrint('ADS: interstitial skipped (frequency cap)');
      return;
    }
    final ad = self._interstitial;
    if (ad == null) {
      debugPrint('ADS: interstitial skipped (not loaded)');
      self._loadInterstitial();
      return;
    }
    self._interstitial = null;
    _showing = true;
    _lastInterstitialShown = DateTime.now();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) =>
          debugPrint('ADS: interstitial shown'),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        noteFullscreen(showing: false);
        debugPrint('ADS: interstitial dismissed');
        self._loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint(
          'ADS: interstitial show failed ${error.code} ${error.message}',
        );
        ad.dispose();
        noteFullscreen(showing: false);
        self._loadInterstitial();
      },
    );
    ad.show();
  }

  void _showAppOpen(String why) {
    if (!_eligible || _showing || !_cooldownOver) {
      debugPrint('ADS: appopen skipped ($why gate)');
      return;
    }
    if (!canShowAppOpen()) {
      debugPrint('ADS: appopen skipped ($why not on main tab)');
      return;
    }
    final ad = _appOpen;
    if (ad == null) {
      debugPrint('ADS: appopen skipped ($why not loaded)');
      _loadAppOpen();
      return;
    }
    if (_appOpenLoadedAt != null &&
        DateTime.now().difference(_appOpenLoadedAt!) >
            const Duration(hours: 4)) {
      ad.dispose();
      _appOpen = null;
      debugPrint('ADS: appopen expired, reloading');
      _loadAppOpen();
      return;
    }
    _appOpen = null;
    _showing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) =>
          debugPrint('ADS: appopen shown ($why)'),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        noteFullscreen(showing: false);
        debugPrint('ADS: appopen dismissed');
        _loadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint(
          'ADS: appopen show failed ${error.code} ${error.message}',
        );
        ad.dispose();
        noteFullscreen(showing: false);
        _loadAppOpen();
      },
    );
    ad.show();
  }
}
