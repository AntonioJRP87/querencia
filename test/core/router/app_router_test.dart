import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/di/injection_container.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/router/app_router.dart';
import 'package:querencia/core/router/placeholder_page.dart';
import 'package:querencia/core/router/route_names.dart';
import 'package:querencia/core/ui/app_theme.dart';
import '../../support/fake_has_saved_game.dart';

Future<void> pumpRouter(
  WidgetTester tester,
  GoRouter router, {
  Locale locale = const Locale('es'),
}) async {
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  // The redirect of the router is asynchronous, so the first page needs a
  // moment to appear.
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('extra routes of a flavor', () {
    GoRoute debugRoute() => GoRoute(
      path: RoutePaths.debug,
      name: RouteNames.debug,
      builder: (context, state) => const Text('the debug page'),
    );

    testWidgets('are added to the router', (tester) async {
      final router = createRouter(
        hasSavedGame: FakeHasSavedGame(),
        extraRoutes: [debugRoute()],
      );
      await pumpRouter(tester, router);

      router.go(RoutePaths.debug);
      await tester.pumpAndSettle();

      expect(find.text('the debug page'), findsOneWidget);
      expect(router.state.name, RouteNames.debug);
    });

    testWidgets('can be reached from the test screen and gone back from', (
      tester,
    ) async {
      final router = createRouter(
        hasSavedGame: FakeHasSavedGame(),
        extraRoutes: [debugRoute()],
      );
      await pumpRouter(tester, router);

      unawaited(router.push(RoutePaths.debug));
      await tester.pumpAndSettle();
      expect(find.text('the debug page'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();

      expect(find.text('the debug page'), findsNothing);
      expect(router.state.name, RouteNames.homeTest);
    });

    test('without them the route does not exist', () {
      final router = createRouter(hasSavedGame: FakeHasSavedGame());

      expect(
        router.configuration.findMatch(Uri.parse(RoutePaths.debug)).isError,
        isTrue,
      );
    });

    test('with them it exists', () {
      final router = createRouter(
        hasSavedGame: FakeHasSavedGame(),
        extraRoutes: [debugRoute()],
      );

      expect(
        router.configuration.findMatch(Uri.parse(RoutePaths.debug)).isError,
        isFalse,
      );
    });
  });

  group('createRouter', () {
    testWidgets('starts on the test home screen', (tester) async {
      final router = createRouter(hasSavedGame: FakeHasSavedGame());
      await pumpRouter(tester, router);

      expect(router.state.name, RouteNames.homeTest);
      expect(find.byType(PlaceholderPage), findsOneWidget);
    });

    testWidgets('every route opens a provisional page', (tester) async {
      final router = createRouter(hasSavedGame: FakeHasSavedGame());
      await pumpRouter(tester, router);

      const routes = {
        RouteNames.loading: RoutePaths.loading,
        RouteNames.menu: RoutePaths.menu,
        RouteNames.createCharacter: RoutePaths.createCharacter,
        RouteNames.choosePuppy: RoutePaths.choosePuppy,
        RouteNames.game: RoutePaths.game,
        RouteNames.notebook: RoutePaths.notebook,
        RouteNames.map: RoutePaths.map,
        RouteNames.settings: RoutePaths.settings,
        RouteNames.credits: RoutePaths.credits,
        RouteNames.homeTest: RoutePaths.homeTest,
        RouteNames.backpack: '${RoutePaths.game}/${RoutePaths.backpack}',
        RouteNames.profiles: '${RoutePaths.game}/${RoutePaths.profiles}',
        RouteNames.shop: '${RoutePaths.game}/${RoutePaths.shop}',
      };
      expect(routes.keys.toSet(), RouteNames.all.toSet());

      for (final entry in routes.entries) {
        router.go(entry.value);
        await tester.pumpAndSettle();

        expect(router.state.name, entry.key, reason: entry.value);
        expect(find.byType(PlaceholderPage), findsOneWidget);
      }
    });

    testWidgets('the start screen can be replaced by the one it is given', (
      tester,
    ) async {
      final router = createRouter(
        hasSavedGame: FakeHasSavedGame(),
        homeTestBuilder: (context) => const Text('the real test screen'),
      );
      await pumpRouter(tester, router);

      expect(find.text('the real test screen'), findsOneWidget);
      expect(find.byType(PlaceholderPage), findsNothing);

      router.go(RoutePaths.menu);
      await tester.pumpAndSettle();

      expect(find.byType(PlaceholderPage), findsOneWidget);
      expect(find.text('the real test screen'), findsNothing);
    });

    test('backpack, profiles and shop are children of the game route', () {
      final router = createRouter(hasSavedGame: FakeHasSavedGame());

      final game = router.configuration.routes.whereType<GoRoute>().singleWhere(
        (route) => route.name == RouteNames.game,
      );

      expect(
        game.routes.whereType<GoRoute>().map((route) => route.name),
        [RouteNames.backpack, RouteNames.profiles, RouteNames.shop],
      );
    });

    test('they are not top-level routes', () {
      final topLevel = createRouter(
        hasSavedGame: FakeHasSavedGame(),
      ).configuration.routes.whereType<GoRoute>().map((route) => route.name);

      expect(topLevel, isNot(contains(RouteNames.backpack)));
      expect(topLevel, isNot(contains(RouteNames.profiles)));
      expect(topLevel, isNot(contains(RouteNames.shop)));
    });
  });

  group('PlaceholderPage', () {
    testWidgets('shows the translated texts in Spanish', (tester) async {
      await pumpRouter(tester, createRouter(hasSavedGame: FakeHasSavedGame()));

      expect(find.text('Querencia'), findsOneWidget);
      expect(find.text('Próximamente'), findsOneWidget);
    });

    testWidgets('shows the translated texts in English', (tester) async {
      await pumpRouter(
        tester,
        createRouter(hasSavedGame: FakeHasSavedGame()),
        locale: const Locale('en'),
      );

      expect(find.text('Querencia'), findsOneWidget);
      expect(find.text('Coming soon'), findsOneWidget);
    });
  });

  group('dependency container', () {
    tearDown(resetDependencies);

    test('registers one router for the whole app', () async {
      await configureDependencies(const AppConfig(Flavor.dev));

      expect(getIt<GoRouter>(), same(getIt<GoRouter>()));
    });
  });
}
