import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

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

  @override
  void initState() {
    super.initState();
    AdConfig.ready.addListener(_maybeLoad);
    PurchaseService.instance.isPro.addListener(_onPro);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLoad();
  }

  Future<void> _maybeLoad() async {
    if (!AdConfig.adsEnabled ||
        !AdConfig.ready.value ||
        PurchaseService.instance.isPro.value ||
        _requested) {
      return;
    }
    _requested = true;
    final width = MediaQuery.of(context).size.width.truncate();
    final size =
        await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;
    final ad = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: size,
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  void _onPro() {
    if (PurchaseService.instance.isPro.value) {
      _ad?.dispose();
      _ad = null;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    PurchaseService.instance.isPro.removeListener(_onPro);
    AdConfig.ready.removeListener(_maybeLoad);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (PurchaseService.instance.isPro.value || !_loaded || ad == null) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
