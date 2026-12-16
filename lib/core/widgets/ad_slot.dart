import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/ad_free.dart';
import '../config/ad_config.dart';
import '../purchases/purchase_service.dart';

/// Adaptive banner. Collapses to nothing until the SDK is ready and an ad has
/// loaded, so layouts never jump and tests (no SDK) render nothing.
class AdSlot extends StatefulWidget {
  const AdSlot({super.key});

  @override
  State<AdSlot> createState() => _AdSlotState();
}

class _AdSlotState extends State<AdSlot> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  // Retry a failed banner: 30 s, 60 s, then every 5 min, five retries max.
  static const _backoff = [
    Duration(seconds: 30),
    Duration(seconds: 60),
    Duration(minutes: 5),
    Duration(minutes: 5),
    Duration(minutes: 5),
  ];
  int _attempts = 0;
  Timer? _retryTimer;

  @override
  void initState() {
    super.initState();
    AdConfig.ready.addListener(_maybeLoad);
    PurchaseService.instance.isPro.addListener(_onPro);
    AdFree.rewardedActive.addListener(_onPro);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLoad();
  }

  Future<void> _maybeLoad() async {
    if (!AdConfig.adsEnabled ||
        !AdConfig.ready.value ||
        AdFree.adsHidden ||
        _requested) {
      return;
    }
    _requested = true;
    final width = MediaQuery.of(context).size.width.truncate();
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;
    final ad = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: size,
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          debugPrint('ADS: banner loaded');
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed (${error.code}): ${error.message}');
          ad.dispose();
          if (mounted) setState(() => _ad = null);
          if (mounted && _attempts < _backoff.length) {
            _retryTimer?.cancel();
            _retryTimer = Timer(_backoff[_attempts++], () {
              if (!mounted) return;
              _requested = false;
              _maybeLoad();
            });
          }
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  void _onPro() {
    if (AdFree.adsHidden) {
      _ad?.dispose();
      _loaded = false;
      _ad = null;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    PurchaseService.instance.isPro.removeListener(_onPro);
    AdFree.rewardedActive.removeListener(_onPro);
    AdConfig.ready.removeListener(_maybeLoad);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (AdFree.adsHidden || !_loaded || ad == null) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
