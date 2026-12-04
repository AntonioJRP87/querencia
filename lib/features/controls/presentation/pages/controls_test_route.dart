import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_bloc.dart';
import 'package:querencia/features/controls/presentation/pages/controls_test_page.dart';

/// File of the big test map, in the folder of the maps of the game.
const String bigMapFileName = 'mapa_grande.tmx';

/// The route of the big map with the controls: creates its bloc once, opens
/// the big map with it and shows [ControlsTestPage].
///
/// `create` builds the bloc (the container gives a new one each time). Only
/// the dev flavor has this route, so the technical details are always on.
class ControlsTestRoute extends StatelessWidget {
  /// Creates the route. [gameBuilder] is for tests; the game writes what it
  /// finds with [logger].
  const ControlsTestRoute({
    required this.create,
    this.gameBuilder,
    this.logger,
    super.key,
  });

  /// Builds the bloc of the screen.
  final ControlsTestBloc Function() create;

  /// Replaces the Flame game, if given.
  final ControlsGameBuilder? gameBuilder;

  /// Where the game writes what it finds, if anywhere.
  final AppLogger? logger;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ControlsTestBloc>(
      create: (_) => create()..add(const ControlsTestOpened(bigMapFileName)),
      child: ControlsTestPage(
        showTechnicalDetails: true,
        gameBuilder: gameBuilder,
        logger: logger,
      ),
    );
  }
}
