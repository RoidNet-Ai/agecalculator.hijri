import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app.dart';
import 'core/config/ad_config.dart';
import 'core/firebase/firebase_boot.dart';
import 'core/purchases/purchase_service.dart';
import 'core/notifications/reminder_service.dart';
import 'core/state/app_store.dart';

/// Runs in the background so the first frame is never delayed.
Future<void> _startMonetisation() async {
  try {
    await PurchaseService.instance.init();
    if (PurchaseService.instance.isPro.value) return; // no ads, no consent
    // UMP consent comes first; ads only start when consent allows.
    final completer = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        completer.complete();
      },
      (_) => completer.complete(),
    );
    await completer.future;
    if (!await ConsentInformation.instance.canRequestAds()) return;
    // iOS: ask for tracking permission before ads start. When it is not
    // granted, ads are requested as non-personalized.
    if (Platform.isIOS) {
      try {
        var status = await AppTrackingTransparency.trackingAuthorizationStatus;
        if (status == TrackingStatus.notDetermined) {
          await Future<void>.delayed(const Duration(milliseconds: 1300));
          status = await AppTrackingTransparency.requestTrackingAuthorization();
        }
        AdConfig.nonPersonalized = status != TrackingStatus.authorized;
      } catch (_) {
        AdConfig.nonPersonalized = true;
      }
    }
    await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: AdConfig.maxAdContentRating));
    await MobileAds.instance.initialize();
    AdConfig.ready.value = true;
  } catch (e) {
    debugPrint('Monetisation init skipped: $e');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBoot.init();

  final initial = await loadInitialState();
  // Rebuild the reminder queue so each person's next birthday is scheduled.
  ReminderService.instance.sync(initial);

  // Smart review prompt: 2nd open, 3 s after launch.
  try {
    final prefs = await SharedPreferences.getInstance();
    final opens = (prefs.getInt('open_count') ?? 0) + 1;
    await prefs.setInt('open_count', opens);
    if (opens == 2) {
      Future.delayed(const Duration(seconds: 3), () async {
        final r = InAppReview.instance;
        if (await r.isAvailable()) await r.requestReview();
      });
    }
  } catch (e) {
    debugPrint('Review prompt skipped: $e');
  }

  // Purchases first (so pro users never see ads), then consent, then ads.
  _startMonetisation();

  runApp(ProviderScope(
    overrides: [initialStateProvider.overrideWithValue(initial)],
    child: const AgeCalculatorApp(),
  ));
}
