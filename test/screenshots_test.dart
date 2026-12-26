import 'dart:io';

import 'package:age_calculator_hijri/core/l10n/strings.dart';
import 'package:age_calculator_hijri/core/state/app_store.dart';
import 'package:age_calculator_hijri/core/theme/app_theme.dart';
import 'package:age_calculator_hijri/features/calculator/calculator_page.dart';
import 'package:age_calculator_hijri/features/convert/convert_page.dart';
import 'package:age_calculator_hijri/features/people/people_page.dart';
import 'package:age_calculator_hijri/features/people/person_page.dart';
import 'package:age_calculator_hijri/features/settings/settings_page.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'seed.dart';

/// Generates store-ready in-app screenshots (golden PNGs) for both locales.
/// Only runs when GENERATE_SCREENSHOTS=1, so normal CI skips it.
///
///   GENERATE_SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens
void main() {
  if (Platform.environment['GENERATE_SCREENSHOTS'] != '1') {
    test('screenshots skipped (set GENERATE_SCREENSHOTS=1)', () {});
    return;
  }

  setUpAll(() async {
    PackageInfo.setMockInitialValues(
      appName: 'Age',
      packageName: 'com.roidnet.agecalculator.hijri',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    for (final f in [
      'Almarai-Regular.ttf',
      'Almarai-Bold.ttf',
      'Almarai-ExtraBold.ttf',
      'Almarai-Light.ttf',
    ]) {
      final data = File('assets/fonts/almarai/$f').readAsBytesSync();
      final loader = FontLoader('Almarai')
        ..addFont(Future.value(ByteData.view(data.buffer)));
      await loader.load();
    }
    final noto = [
      'assets/fonts/notosans/NotoSans-Regular.ttf',
      'assets/fonts/notosans/NotoSans-Bold.ttf',
    ];
    for (final spec in {
      'ReadexPro': ['readex', ['Regular', 'Medium', 'SemiBold', 'Bold']],
      'Cairo': ['cairo', ['Regular', 'Medium', 'SemiBold', 'Bold']],
    }.entries) {
      final l = FontLoader(spec.key);
      final dir = spec.value[0] as String;
      for (final w in spec.value[1] as List<String>) {
        final data = File(
          'assets/fonts/$dir/${spec.key}-$w.ttf',
        ).readAsBytesSync();
        l.addFont(Future.value(ByteData.view(data.buffer)));
      }
      await l.load();
    }
    final nl = FontLoader('NotoSans');
    for (final f in noto) {
      final data = File(f).readAsBytesSync();
      nl.addFont(Future.value(ByteData.view(data.buffer)));
    }
    await nl.load();
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot != null) {
      final icons = File(
        '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ).readAsBytesSync();
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.buffer)));
      await loader.load();
    }
  });

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget page, {
    required String lang,
    double scroll = 0,
    bool dark = false,
    String? suffix,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialStateProvider.overrideWithValue(seedState(lang: lang)),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          supportedLocales: [for (final c in Strings.supportedCodes) Locale(c)],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: appTheme(
            dark ? Brightness.dark : Brightness.light,
            AppColors.accent,
            arabic: lang == 'ar' || lang == 'ur',
            lang: lang,
          ),
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (scroll != 0) {
      await tester.drag(find.byType(ListView).first, Offset(0, -scroll));
      await tester.pumpAndSettle();
    }
    // test/goldens/ is gitignored: the captures are build output, not source,
    // so a fresh clone has no set to compare against. This used to fail with
    // "Could not be compared against non-existent file", which reads as a
    // broken app and is not one.
    final golden = File('goldens/${name}_$lang.png');
    if (!golden.existsSync()) {
      markTestSkipped(
          'no committed golden set at goldens - test/goldens is gitignored; '
          'run with --update-goldens to create it');
      return;
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(golden.path));
  }

  group('screenshots', () {
    for (final lang in Strings.supportedCodes) {
      final l = lang.toUpperCase();
      testWidgets(
        'calculator $l',
        (t) => shot(t, 'calculator', const CalculatorPage(), lang: lang),
      );
      testWidgets(
        'calculator lower $l',
        (t) => shot(
          t,
          'calculator_lower',
          const CalculatorPage(),
          lang: lang,
          scroll: 1100,
        ),
      );
      testWidgets(
        'people $l',
        (t) => shot(t, 'people', const PeoplePage(), lang: lang),
      );
      testWidgets(
        'convert $l',
        (t) => shot(t, 'convert', const ConvertPage(), lang: lang),
      );
      testWidgets(
        'convert lower $l',
        (t) => shot(
          t,
          'convert_lower',
          const ConvertPage(),
          lang: lang,
          scroll: 800,
        ),
      );
      testWidgets(
        'convert events $l',
        (t) => shot(
          t,
          'convert_events',
          const ConvertPage(),
          lang: lang,
          scroll: 1600,
        ),
      );
      testWidgets(
        'calculator dark $l',
        (t) => shot(
          t,
          'calculator_dark',
          const CalculatorPage(),
          lang: lang,
          dark: true,
        ),
      );
      testWidgets(
        'people dark $l',
        (t) =>
            shot(t, 'people_dark', const PeoplePage(), lang: lang, dark: true),
      );
      testWidgets(
        'settings $l',
        (t) => shot(t, 'settings', const SettingsPage(), lang: lang),
      );
      testWidgets(
        'person $l',
        (t) => shot(t, 'person', const PersonPage(personId: 'p0'), lang: lang),
      );
      // The empty add form. The store frame that promises "add a birthday"
      // showed the edit screen with a saved record in it, so the picture said
      // one thing and showed another.
      testWidgets(
        'person_new $l',
        (t) => shot(t, 'person_new', const PersonPage(), lang: lang),
      );
    }
  });
}
