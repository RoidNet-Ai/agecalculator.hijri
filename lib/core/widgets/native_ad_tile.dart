import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/ad_free.dart';
import '../config/ad_config.dart';

/// A native ad in a list, rendered by the app's own platform factory
/// ('listTile': Android ListTileNativeAdFactory with a real MediaView,
/// iOS ListTileNativeAdFactory with a real MediaView) and labelled as an
/// ad by the factory layout itself. Collapses to nothing until an ad has
/// actually loaded, and never shows to Pro / during the ad-free day.
class NativeAdTile extends StatefulWidget {
  const NativeAdTile({super.key});

  @override
  State<NativeAdTile> createState() => _NativeAdTileState();
}

class _NativeAdTileState extends State<NativeAdTile> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  int _retries = 0;

  void _maybeLoad() {
    if (_requested ||
        !mounted ||
        !AdConfig.ready.value ||
        AdFree.adsHidden) {
      return;
    }
    _requested = true;
    final ad = NativeAd(
      adUnitId: AdConfig.nativeUnitId,
      factoryId: 'listTile',
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          debugPrint('ADS: native loaded');
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('ADS: native ${error.code} ${error.message}');
          ad.dispose();
          if (mounted && _retries < 5) {
            _retries++;
            _requested = false;
            Future.delayed(Duration(seconds: 10 * _retries), _maybeLoad);
          }
        },
      ),
    );
    _ad = ad;
    debugPrint('ADS: native requesting');
    ad.load();
  }

  void _onHidden() {
    if (AdFree.adsHidden) {
      _ad?.dispose();
      _ad = null;
      _loaded = false;
    }
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    AdConfig.ready.addListener(_maybeLoad);
    AdFree.rewardedActive.addListener(_onHidden);
    _maybeLoad();
  }

  @override
  void dispose() {
    AdConfig.ready.removeListener(_maybeLoad);
    AdFree.rewardedActive.removeListener(_onHidden);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (AdFree.adsHidden || !_loaded || ad == null) {
      return const SizedBox.shrink();
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(height: 300, child: AdWidget(ad: ad)),
    );
  }
}
