import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/game/world_time/world_time_inputs.dart';

part 'map_test_state.freezed.dart';

/// What the screen of the test map shows.
@freezed
sealed class MapTestState with _$MapTestState {
  /// The map is being read and checked.
  const factory MapTestState.loading() = MapTestLoading;

  /// The map is valid and ready to be played on, with the light and the
  /// weather of [worldTime] if it could be loaded (spec 009, RF-12).
  const factory MapTestState.ready(
    WorldMap map, {
    WorldTimeInputs? worldTime,
  }) = MapTestReady;

  /// The map could not be loaded, and why.
  const factory MapTestState.failed(Failure failure) = MapTestFailed;
}
