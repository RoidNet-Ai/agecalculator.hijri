import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../l10n/strings.dart';
import 'purchase_service.dart';

/// Bottom sheet that offers "Remove ads" once, priced from the store.
/// Closing it without buying immediately shows the real discount offer
/// (owner rule); closing that goes back. The discount sheet only shows
/// when a real, cheaper discount product exists in the store offering.
Future<void> showPaywall(BuildContext context) async {
  final svc = PurchaseService.instance;
  final package = await svc.removeAdsPackage();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _Paywall(package: package),
  );
  if (!context.mounted || svc.isPro.value) return;
  final discount = await svc.discountPackage();
  if (!context.mounted || discount == null) return;
  final cheaper =
      package == null ||
      discount.storeProduct.price < package.storeProduct.price;
  if (!cheaper) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _Paywall(package: discount, discount: true),
  );
}

class _Paywall extends StatefulWidget {
  const _Paywall({required this.package, this.discount = false});
  final Package? package;
  final bool discount;

  @override
  State<_Paywall> createState() => _PaywallState();
}

class _PaywallState extends State<_Paywall> {
  bool _busy = false;

  Future<void> _buy() async {
    final p = widget.package;
    if (p == null) return;
    setState(() => _busy = true);
    final ok = await PurchaseService.instance.buy(p);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context);
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await PurchaseService.instance.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr(ok ? 'restoreDone' : 'restoreNone'))),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = widget.package;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.workspace_premium_rounded,
              size: 44,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              context.tr(widget.discount ? 'discountTitle' : 'removeAds'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr(
                widget.discount ? 'discountBody' : 'removeAdsBody',
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy || p == null ? null : _buy,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: _busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        p == null
                            ? context.tr('storeUnavailable')
                            : context.tr('removeAdsBuy', {
                                'price': p.storeProduct.priceString,
                              }),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('removeAdsOnce'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            TextButton(
              onPressed: _busy ? null : _restore,
              child: Text(context.tr('restorePurchases')),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse(AppConfig.termsOfUseUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(context.tr('termsOfUse')),
                ),
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse(AppConfig.privacyPolicyUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(context.tr('privacyPolicy')),
                ),
              ],
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.tr('notNow')),
            ),
          ],
        ),
      ),
    );
  }
}
