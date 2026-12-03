import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/features/home_test/presentation/bloc/home_test_bloc.dart';
import 'package:querencia/features/home_test/presentation/pages/home_test_page.dart';

/// The route of the test screen: creates its bloc, tells it what was
/// recovered when the game started and shows [HomeTestPage].
///
/// The game is only shown once it has started, so the startup is ready by the
/// time this is built; if it somehow is not, it shows a first opening.
class HomeTestRoute extends StatelessWidget {
  /// Creates the route. `createBloc` makes a new [HomeTestBloc].
  const HomeTestRoute({
    required this.createBloc,
    this.gameBuilder,
    this.debugControlsBuilder,
    super.key,
  });

  /// Makes the bloc of the screen.
  final HomeTestBloc Function() createBloc;

  /// Replaces the Flame game on the screen, if given (used by tests).
  final WidgetBuilder? gameBuilder;

  /// Builds extra controls for the team under the texts, if given.
  final WidgetBuilder? debugControlsBuilder;

  @override
  Widget build(BuildContext context) {
    final startup = context.read<StartupBloc>().state;
    final catchUp = switch (startup) {
      StartupReady(:final catchUp) => catchUp,
      _ => CatchUp.none,
    };

    return BlocProvider<HomeTestBloc>(
      create: (_) => createBloc()..add(HomeTestStarted(catchUp)),
      child: HomeTestPage(
        gameBuilder: gameBuilder,
        debugControlsBuilder: debugControlsBuilder,
      ),
    );
  }
}
