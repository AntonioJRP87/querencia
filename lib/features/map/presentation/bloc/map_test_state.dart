import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';

part 'map_test_state.freezed.dart';

/// What the screen of the test map shows.
@freezed
sealed class MapTestState with _$MapTestState {
  /// The map is being read and checked.
  const factory MapTestState.loading() = MapTestLoading;

  /// The map is valid and ready to be played on.
  const factory MapTestState.ready(WorldMap map) = MapTestReady;

  /// The map could not be loaded, and why.
  const factory MapTestState.failed(Failure failure) = MapTestFailed;
}
