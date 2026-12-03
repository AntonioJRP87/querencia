import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/router/app_router.dart';
import 'package:querencia/core/router/route_names.dart';
import 'package:querencia/core/ui/app_theme.dart';

import '../../support/fake_has_saved_game.dart';

void main() {
  const gamePaths = {
    RouteNames.game: RoutePaths.game,
    RouteNames.backpack: '${RoutePaths.game}/${RoutePaths.backpack}',
    RouteNames.profiles: '${RoutePaths.game}/${RoutePaths.profiles}',
    RouteNames.shop: '${RoutePaths.game}/${RoutePaths.shop}',
  };

  const otherPaths = {
    RouteNames.loading: RoutePaths.loading,
    RouteNames.menu: RoutePaths.menu,
    RouteNames.createCharacter: RoutePaths.createCharacter,
    RouteNames.choosePuppy: RoutePaths.choosePuppy,
    RouteNames.notebook: RoutePaths.notebook,
    RouteNames.map: RoutePaths.map,
    RouteNames.settings: RoutePaths.settings,
    RouteNames.credits: RoutePaths.credits,
    RouteNames.homeTest: RoutePaths.homeTest,
  };

  Future<GoRouter> pumpRouter(
    WidgetTester tester,
    FakeHasSavedGame hasSavedGame,
  ) async {
    final router = createRouter(hasSavedGame: hasSavedGame);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  group('without a saved game', () {
    for (final entry in gamePaths.entries) {
      testWidgets('${entry.value} goes to create the character', (
        tester,
      ) async {
        final router = await pumpRouter(
          tester,
          FakeHasSavedGame(saved: false),
        );

        router.go(entry.value);
        await tester.pumpAndSettle();

        expect(router.state.name, RouteNames.createCharacter);
        expect(router.state.matchedLocation, RoutePaths.createCharacter);
      });
    }

    testWidgets('a failure reading the saved game counts as no game', (
      tester,
    ) async {
      final router = await pumpRouter(
        tester,
        FakeHasSavedGame(failure: const StorageFailure('cannot read')),
      );

      router.go(RoutePaths.game);
      await tester.pumpAndSettle();

      expect(router.state.name, RouteNames.createCharacter);
    });
  });

  group('with a saved game', () {
    for (final entry in gamePaths.entries) {
      testWidgets('${entry.value} goes in', (tester) async {
        final router = await pumpRouter(tester, FakeHasSavedGame());

        router.go(entry.value);
        await tester.pumpAndSettle();

        expect(router.state.name, entry.key);
        expect(router.state.matchedLocation, entry.value);
      });
    }
  });

  group('the other routes', () {
    for (final saved in [true, false]) {
      for (final entry in otherPaths.entries) {
        testWidgets(
          '${entry.value} is not redirected (saved game: $saved)',
          (tester) async {
            final fake = FakeHasSavedGame(saved: saved);
            final router = await pumpRouter(tester, fake);

            router.go(entry.value);
            await tester.pumpAndSettle();

            expect(router.state.name, entry.key);
            expect(fake.calls, 0, reason: 'the saved game is not even asked');
          },
        );
      }
    }
  });

  group('asking for the saved game', () {
    testWidgets('is done every time the game is entered, not cached', (
      tester,
    ) async {
      final fake = FakeHasSavedGame(saved: false);
      final router = await pumpRouter(tester, fake);

      router.go(RoutePaths.game);
      await tester.pumpAndSettle();
      expect(router.state.name, RouteNames.createCharacter);

      fake.saved = true;
      router.go(RoutePaths.game);
      await tester.pumpAndSettle();

      expect(router.state.name, RouteNames.game);
      expect(fake.calls, 2);
    });

    testWidgets('the start screen opens without asking for it', (
      tester,
    ) async {
      final fake = FakeHasSavedGame(saved: false);
      final router = await pumpRouter(tester, fake);

      expect(router.state.name, RouteNames.homeTest);
      expect(fake.calls, 0);
    });
  });
}
