import 'package:go_router/go_router.dart';
import 'package:querencia/core/router/placeholder_page.dart';
import 'package:querencia/core/router/route_names.dart';

/// Builds the router of the app.
///
/// The app starts on the provisional test home screen. Every route shows a
/// [PlaceholderPage] until its real screen exists. Panels over the game are
/// children of the game route.
GoRouter createRouter() {
  GoRoute page(String path, String name, {List<RouteBase> routes = const []}) {
    return GoRoute(
      path: path,
      name: name,
      builder: (context, state) => const PlaceholderPage(),
      routes: routes,
    );
  }

  return GoRouter(
    initialLocation: RoutePaths.homeTest,
    routes: [
      page(RoutePaths.loading, RouteNames.loading),
      page(RoutePaths.menu, RouteNames.menu),
      page(RoutePaths.createCharacter, RouteNames.createCharacter),
      page(RoutePaths.choosePuppy, RouteNames.choosePuppy),
      page(
        RoutePaths.game,
        RouteNames.game,
        routes: [
          page(RoutePaths.backpack, RouteNames.backpack),
          page(RoutePaths.profiles, RouteNames.profiles),
          page(RoutePaths.shop, RouteNames.shop),
        ],
      ),
      page(RoutePaths.notebook, RouteNames.notebook),
      page(RoutePaths.map, RouteNames.map),
      page(RoutePaths.settings, RouteNames.settings),
      page(RoutePaths.credits, RouteNames.credits),
      page(RoutePaths.homeTest, RouteNames.homeTest),
    ],
  );
}
