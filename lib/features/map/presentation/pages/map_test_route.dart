import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/features/map/presentation/bloc/map_test_bloc.dart';
import 'package:querencia/features/map/presentation/pages/map_test_page.dart';

/// File of the test map, in the folder of the maps of the game.
const String testMapFileName = 'mapa_prueba.tmx';

/// The route of the test map: creates its bloc once, opens the test map with
/// it and shows [MapTestPage].
///
/// `create` builds the bloc (the container gives a new one each time). Only
/// the dev flavor has this route, so the technical details are always on.
class MapTestRoute extends StatelessWidget {
  /// Creates the route. [gameBuilder] is for tests.
  const MapTestRoute({required this.create, this.gameBuilder, super.key});

  /// Builds the bloc of the screen.
  final MapTestBloc Function() create;

  /// Replaces the Flame game, if given.
  final MapGameBuilder? gameBuilder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MapTestBloc>(
      create: (_) => create()..add(const MapTestOpened(testMapFileName)),
      child: MapTestPage(showTechnicalDetails: true, gameBuilder: gameBuilder),
    );
  }
}
