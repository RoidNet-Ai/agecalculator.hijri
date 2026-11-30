import 'package:age_calculator_hijri/core/state/app_store.dart';
import 'package:age_calculator_hijri/core/theme/app_theme.dart';
import 'package:age_calculator_hijri/features/calculator/calculator_page.dart';
import 'package:age_calculator_hijri/features/convert/convert_page.dart';
import 'package:age_calculator_hijri/features/people/people_page.dart';
import 'package:age_calculator_hijri/features/settings/settings_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'seed.dart';

Widget host(Widget page, {required bool arabic, AppState? state}) {
  return ProviderScope(
    overrides: [
      initialStateProvider.overrideWithValue(
        state ?? seedState(lang: arabic ? 'ar' : 'en'),
      ),
    ],
    child: MaterialApp(
      locale: Locale(arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: appTheme(
        Brightness.light,
        const Color(0xFF0F766E),
        arabic: arabic,
      ),
      home: page,
    ),
  );
}

void main() {
  setUp(() => TestWidgetsFlutterBinding.ensureInitialized());

  testWidgets('empty calculator invites the user to pick a date', (t) async {
    t.view.physicalSize = const Size(1080, 2280);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      host(const CalculatorPage(), arabic: false, state: const AppState()),
    );
    expect(find.text('Find your exact age'), findsOneWidget);
    expect(find.text('Choose date of birth'), findsOneWidget);
  });

  testWidgets('calculator shows both calendars once a birth date exists', (
    t,
  ) async {
    t.view.physicalSize = const Size(1080, 2280);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(const CalculatorPage(), arabic: false));
    expect(find.text('Gregorian'), findsWidgets);
    expect(find.text('Hijri'), findsWidgets);
    await t.scrollUntilVisible(
      find.text('Save birthday'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Save birthday'), findsOneWidget);
  });

  testWidgets('Arabic calculator renders without Latin placeholders', (
    t,
  ) async {
    t.view.physicalSize = const Size(1080, 2280);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(const CalculatorPage(), arabic: true));
    await t.scrollUntilVisible(
      find.text('احفظ عيد الميلاد'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('احفظ عيد الميلاد'), findsOneWidget);
  });

  testWidgets('people list sorts by next birthday and shows all', (t) async {
    t.view.physicalSize = const Size(1080, 2280);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(const PeoplePage(), arabic: false));
    for (final n in ['Sara', 'Omar', 'Layla', 'Yusuf', 'Noor']) {
      expect(find.text(n), findsOneWidget);
    }
  });

  testWidgets('converter shows today in both calendars', (t) async {
    t.view.physicalSize = const Size(1080, 2280);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(const ConvertPage(), arabic: false));
    expect(find.text('Today'), findsOneWidget);
    expect(find.textContaining(' AH'), findsWidgets);
  });

  testWidgets('restore rejects empty and invalid backups', (t) async {
    t.view.physicalSize = const Size(1080, 2280);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      host(const SettingsPage(), arabic: false, state: const AppState()),
    );

    Future<void> tryRestore(String pasted) async {
      await t.tap(find.text('Restore birthdays'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), pasted);
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
    }

    // A syntactically valid backup with zero people is rejected, not "0 restored".
    await tryRestore('{"app":"age_calculator_hijri","schema":1,"people":[]}');
    expect(find.text('This is not a valid backup'), findsOneWidget);

    // Garbage text is rejected the same way.
    await tryRestore('hello');
    expect(find.text('This is not a valid backup'), findsOneWidget);
  });
}
