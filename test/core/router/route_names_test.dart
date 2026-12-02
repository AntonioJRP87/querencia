import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/router/route_names.dart';

void main() {
  group('RouteNames', () {
    test('has a constant name for every screen of the game', () {
      expect(RouteNames.all, [
        RouteNames.loading,
        RouteNames.menu,
        RouteNames.createCharacter,
        RouteNames.choosePuppy,
        RouteNames.game,
        RouteNames.notebook,
        RouteNames.map,
        RouteNames.settings,
        RouteNames.credits,
        RouteNames.homeTest,
        RouteNames.backpack,
        RouteNames.profiles,
        RouteNames.shop,
      ]);
    });

    test('names are not empty and not repeated', () {
      expect(RouteNames.all.every((name) => name.isNotEmpty), isTrue);
      expect(RouteNames.all.toSet(), hasLength(RouteNames.all.length));
    });
  });

  group('RoutePaths', () {
    test('top-level paths start with a slash and are not repeated', () {
      final paths = [
        RoutePaths.loading,
        RoutePaths.menu,
        RoutePaths.createCharacter,
        RoutePaths.choosePuppy,
        RoutePaths.game,
        RoutePaths.notebook,
        RoutePaths.map,
        RoutePaths.settings,
        RoutePaths.credits,
        RoutePaths.homeTest,
      ];

      expect(paths.every((path) => path.startsWith('/')), isTrue);
      expect(paths.toSet(), hasLength(paths.length));
    });

    test('panels over the game are relative child paths', () {
      for (final path in [
        RoutePaths.backpack,
        RoutePaths.profiles,
        RoutePaths.shop,
      ]) {
        expect(path.startsWith('/'), isFalse, reason: path);
      }
    });
  });
}
