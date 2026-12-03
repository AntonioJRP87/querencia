import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/router/placeholder_page.dart';
import 'package:querencia/core/router/route_names.dart';

/// Builds the router of the app.
///
/// The app starts on the provisional test home screen. Every route shows a
/// [PlaceholderPage] until its real screen exists. Panels over the game are
/// children of the game route.
///
/// Entering the game, or any panel over it, without a saved game sends the
/// player to create the character. `hasSavedGame` is asked every time, only
/// for those routes; if it cannot tell, there is taken to be no saved game.
///
/// `homeTestBuilder` builds the test screen, the start of the app; without it
/// that route is a [PlaceholderPage] like the rest. `extraRoutes` are the
/// routes a flavor adds, such as the debug menu of dev.
GoRouter createRouter({
  required UseCase<bool, NoParams> hasSavedGame,
  WidgetBuilder? homeTestBuilder,
  List<RouteBase> extraRoutes = const [],
}) {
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
    redirect: (context, state) async {
      if (!_isGame(state.matchedLocation)) return null;

      final result = await hasSavedGame(const NoParams());
      return result.getOrElse((_) => false) ? null : RoutePaths.createCharacter;
    },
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
      GoRoute(
        path: RoutePaths.homeTest,
        name: RouteNames.homeTest,
        builder: (context, state) =>
            homeTestBuilder?.call(context) ?? const PlaceholderPage(),
      ),
      ...extraRoutes,
    ],
  );
}

bool _isGame(String location) =>
    location == RoutePaths.game || location.startsWith('${RoutePaths.game}/');
