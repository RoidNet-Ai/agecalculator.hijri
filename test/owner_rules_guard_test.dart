import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Owner rules that must never regress (Muhammad, 2026-12-15):
/// Latin digits only, Syrian WhatsApp button only (number never shown as
/// text, no Turkish number), development-intent WhatsApp message, all
/// five ad formats wired, native MediaView factories, discount paywall.
void main() {
  final lib = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();
  String read(String p) => File(p).readAsStringSync();
  final allLib = lib.map((f) => f.readAsStringSync()).join('\n');

  test('no Arabic-Indic digits anywhere in lib/', () {
    final bad = RegExp(r'[\u0660-\u0669\u06F0-\u06F9]');
    for (final f in lib) {
      expect(bad.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
    }
  });

  test('only the Syrian WhatsApp number, never displayed as text', () {
    expect(allLib.contains('+905'), isFalse, reason: 'Turkish number');
    expect(read('lib/core/config/app_config.dart'),
        contains("whatsappNumber = '+963933025098'"));
    // The number itself is only used to build the wa.me link.
    for (final f in lib) {
      if (f.path.endsWith('app_config.dart')) continue;
      expect(f.readAsStringSync().contains('933025098'), isFalse,
          reason: f.path);
      expect(f.readAsStringSync().contains('contactPhone'), isFalse,
          reason: '${f.path} shows a phone number as text');
    }
  });

  test('WhatsApp message is the development-intent wording', () {
    final cfg = read('lib/core/config/app_config.dart');
    expect(cfg, contains('أرغب في الاستفسار عن خدمات تطوير التطبيقات'));
    expect(cfg, contains('custom app development services'));
    expect(allLib.contains('ملاحظات تطبيق'), isFalse);
  });

  test('all five ad formats are wired with real ids', () {
    final cfg = read('lib/core/config/ad_config.dart');
    for (final format in [
      'banner',
      'interstitial',
      'rewarded',
      'native',
      'appOpen',
    ]) {
      expect(cfg, contains("'$format'"), reason: format);
    }
    expect(allLib, contains('InterstitialAd.load'));
    expect(allLib, contains('AppOpenAd.load'));
    expect(allLib, contains('RewardedAd.load'));
    expect(allLib, contains('NativeAd('));
    expect(allLib, contains('BannerAd('));
    // Banner above the slim bottom bar in the shell.
    final app = read('lib/app.dart');
    expect(app.indexOf('AdSlot()') < app.indexOf('NavigationBar('), isTrue);
    expect(app, contains('height: 64'));
  });

  test('native ads use own MediaView factories, labelled Ad', () {
    final kt = read(
        'android/app/src/main/kotlin/com/roidnet/agecalculator/hijri/ListTileNativeAdFactory.kt');
    expect(kt, contains('MediaView'));
    expect(kt, contains('mediaContent'));
    final layout =
        read('android/app/src/main/res/layout/native_ad_list_tile.xml');
    expect(layout, contains('MediaView'));
    expect(layout, contains('android:text="Ad"'));
    final swift = read('ios/Runner/AppDelegate.swift');
    expect(swift, contains('MediaView()'));
    expect(swift, contains('mediaContent'));
  });

  test('closing the paywall shows the real discount offer', () {
    final paywall = read('lib/core/purchases/paywall.dart');
    expect(paywall, contains('discountPackage()'));
    expect(paywall, contains('discount: true'));
    expect(read('lib/core/config/iap_config.dart'),
        contains('pro_lifetime_discount'));
  });

  test('rewarded entry is visible before any limit', () {
    expect(read('lib/features/calculator/calculator_page.dart'),
        contains('_RewardedCard'));
    expect(allLib, contains('grant24Hours'));
  });
}
