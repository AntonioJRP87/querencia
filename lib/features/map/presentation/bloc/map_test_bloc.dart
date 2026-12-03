import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/map/domain/usecases/load_map.dart';
import 'package:querencia/features/map/presentation/bloc/map_test_event.dart';
import 'package:querencia/features/map/presentation/bloc/map_test_state.dart';

export 'package:querencia/features/map/presentation/bloc/map_test_event.dart';
export 'package:querencia/features/map/presentation/bloc/map_test_state.dart';

/// Loads the test map and tells the screen how it went.
///
/// If the map is not valid, every issue is written to the log (not only the
/// first one), so the whole list can be fixed at once.
class MapTestBloc extends Bloc<MapTestEvent, MapTestState> {
  /// Creates the bloc.
  MapTestBloc({required this._loadMap, required this._logger})
    : super(const MapTestState.loading()) {
    on<MapTestOpened>(_onOpened);
  }

  final LoadMap _loadMap;
  final AppLogger _logger;

  Future<void> _onOpened(
    MapTestOpened event,
    Emitter<MapTestState> emit,
  ) async {
    // A bloc always emits its first state, even if it is the initial one.
    if (state is! MapTestLoading) emit(const MapTestState.loading());

    final result = await _loadMap(
      LoadMapParams(fileName: event.fileName, requireStart: true),
    );
    result.match(
      (failure) {
        if (failure is DesignDataFailure) {
          for (final issue in failure.issues) {
            _logger.error('Map issue: $issue');
          }
        } else {
          _logger.error(failure.message, error: failure.cause);
        }
        emit(MapTestState.failed(failure));
      },
      (map) => emit(MapTestState.ready(map)),
    );
  }
}
