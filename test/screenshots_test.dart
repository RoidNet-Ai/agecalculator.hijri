import 'dart:io';

import 'package:age_calculator_hijri/core/state/app_store.dart';
import 'package:age_calculator_hijri/core/theme/app_theme.dart';
import 'package:age_calculator_hijri/features/calculator/calculator_page.dart';
import 'package:age_calculator_hijri/features/convert/convert_page.dart';
import 'package:age_calculator_hijri/features/people/people_page.dart';
import 'package:age_calculator_hijri/features/people/person_page.dart';
import 'package:age_calculator_hijri/features/settings/settings_page.dart';
import 'package:flutter/services.dart';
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
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot != null) {
      final icons = File(
              '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
          .readAsBytesSync();
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.buffer)));
      await loader.load();
    }
  });

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget page, {
    required bool arabic,
    double scroll = 0,
  }) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialStateProvider.overrideWithValue(seedState(arabic: arabic)),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(arabic ? 'ar' : 'en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: appTheme(Brightness.light, const Color(0xFF0F766E),
              arabic: arabic),
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (scroll != 0) {
      await tester.drag(find.byType(ListView).first, Offset(0, -scroll));
      await tester.pumpAndSettle();
    }
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/${name}_${arabic ? 'ar' : 'en'}.png'));
  }

  group('screenshots', () {
    for (final arabic in [false, true]) {
      final l = arabic ? 'AR' : 'EN';
      testWidgets('calculator $l',
          (t) => shot(t, 'calculator', const CalculatorPage(), arabic: arabic));
      testWidgets(
          'calculator lower $l',
          (t) => shot(t, 'calculator_lower', const CalculatorPage(),
              arabic: arabic, scroll: 1100));
      testWidgets('people $l',
          (t) => shot(t, 'people', const PeoplePage(), arabic: arabic));
      testWidgets('convert $l',
          (t) => shot(t, 'convert', const ConvertPage(), arabic: arabic));
      testWidgets('settings $l',
          (t) => shot(t, 'settings', const SettingsPage(), arabic: arabic));
      testWidgets(
          'person $l',
          (t) => shot(t, 'person', const PersonPage(personId: 'p0'),
              arabic: arabic));
    }
  });
}
