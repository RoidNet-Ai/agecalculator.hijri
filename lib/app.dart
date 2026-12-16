import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/ads/fullscreen_ads.dart';
import 'core/l10n/strings.dart';
import 'core/widgets/ad_slot.dart';
import 'core/state/app_store.dart';
import 'core/theme/app_theme.dart';
import 'features/calculator/calculator_page.dart';
import 'core/notifications/reminder_service.dart';
import 'features/convert/convert_page.dart';
import 'features/people/people_page.dart';
import 'features/people/person_page.dart';
import 'features/quiz/quiz_page.dart';
import 'features/settings/settings_page.dart';
import 'features/splash/splash_page.dart';

/// Brand accent: deep teal-green.
const _accent = Color(0xFF5B3FA6);

final _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/home', builder: (_, _) => const CalculatorPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/people', builder: (_, _) => const PeoplePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/convert', builder: (_, _) => const ConvertPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/quiz', builder: (_, _) => const QuizPage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
          ],
        ),
      ],
    ),
    GoRoute(path: '/person/new', builder: (_, _) => const PersonPage()),
    GoRoute(
      path: '/person/:id',
      builder: (_, state) => PersonPage(personId: state.pathParameters['id']),
    ),
  ],
);

class AgeCalculatorApp extends ConsumerWidget {
  const AgeCalculatorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    ref.listen(appProvider, (prev, next) {
      if (prev == null ||
          prev.people != next.people ||
          prev.reminders != next.reminders ||
          prev.localeCode != next.localeCode) {
        ReminderService.instance.sync(next);
      }
    });
    final systemLocale = View.of(context).platformDispatcher.locale;
    final effectiveCode = app.localeCode == 'system'
        ? systemLocale.languageCode
        : app.localeCode;
    final locale = app.localeCode == 'system' ? null : Locale(app.localeCode);
    final lang = Strings.supportedCodes.contains(effectiveCode)
        ? effectiveCode
        : 'en';
    final arabic = lang == 'ar' || lang == 'ur';
    final mode = switch (app.themeCode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return MaterialApp.router(
      routerConfig: _router,
      onGenerateTitle: (context) => context.tr('appName'),
      locale: locale,
      supportedLocales: [for (final c in Strings.supportedCodes) Locale(c)],
      localeResolutionCallback: (l, supported) {
        if (l != null && Strings.supportedCodes.contains(l.languageCode)) {
          return Locale(l.languageCode);
        }
        return const Locale('en');
      },
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      themeMode: mode,
      theme: appTheme(Brightness.light, _accent, arabic: arabic, lang: lang),
      darkTheme: appTheme(Brightness.dark, _accent, arabic: arabic, lang: lang),
    );
  }
}

class _Shell extends ConsumerStatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<_Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<_Shell> {
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    // App-open ads only once a main tab is showing, never on splash.
    FullScreenAds.canShowAppOpen = () => mounted;
    FullScreenAds.start();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    return PopScope(
      canPop: shell.currentIndex != 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (shell.currentIndex != 0) {
          shell.goBranch(0);
          return;
        }
        // Double-tap back to exit on the home tab (RoidNet standard).
        final now = DateTime.now();
        if (_lastBackPress == null ||
            now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
          _lastBackPress = now;
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(context.tr('pressBackAgain')),
                duration: const Duration(seconds: 2),
              ),
            );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Banner fully above the slim bottom bar; collapses when
            // unfilled or Pro, leaving no empty frame.
            const AdSlot(),
            NavigationBar(
              height: 64,
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.cake_outlined),
              selectedIcon: const Icon(Icons.cake_rounded),
              label: context.tr('tabCalculator'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.event_note_outlined),
              selectedIcon: const Icon(Icons.event_note_rounded),
              label: context.tr('tabPeople'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.swap_horiz_rounded),
              selectedIcon: const Icon(Icons.swap_horiz_rounded),
              label: context.tr('tabConvert'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.quiz_outlined),
              selectedIcon: const Icon(Icons.quiz_rounded),
              label: context.tr('tabQuiz'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: context.tr('tabSettings'),
            ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
