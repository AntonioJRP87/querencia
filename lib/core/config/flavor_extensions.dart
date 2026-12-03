import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// What a flavor adds to the app on top of what every flavor has.
///
/// The dev flavor uses it for its debugging tools, and the prod flavor adds
/// nothing, so the app does not even import them. By default there is
/// nothing.
class FlavorExtensions {
  /// Creates the extensions of a flavor.
  const FlavorExtensions({
    this.routes = const [],
    this.aboveRouter,
    this.homeTestControls,
    this.afterDatabaseOpen = const [],
  });

  /// Routes added to the router.
  final List<RouteBase> routes;

  /// Wraps the app so that every route can read what it provides, such as
  /// the blocs of the debugging tools. It sits below the blocs that every
  /// flavor has (language, startup, autosave), so it can read them.
  final Widget Function(Widget child)? aboveRouter;

  /// Builds the controls shown under the texts of the test screen, if any.
  final WidgetBuilder? homeTestControls;

  /// Steps run when the game starts, once the database is open and before
  /// anything reads the game time. They handle their own errors.
  final List<Future<void> Function()> afterDatabaseOpen;
}
