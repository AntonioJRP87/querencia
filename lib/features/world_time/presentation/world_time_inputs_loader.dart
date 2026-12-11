import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';
import 'package:querencia/game/world_time/world_time_inputs.dart';

/// Loads what a map game needs to show the world time (spec 009, RF-12):
/// the setup, with the clock of the game (RF-39), the use case of the
/// weather days and the logger.
///
/// The screens of the maps call it once the map is ready. If the setup
/// cannot be had it is logged and there is no world time: the map opens
/// all the same, without light or weather (RF-43).
class WorldTimeInputsLoader {
  /// Creates the loader.
  WorldTimeInputsLoader({
    required this._loadSetup,
    required this._clock,
    required this._getDisplayedWeatherDays,
    required this._logger,
  });

  final LoadWorldTimeSetup _loadSetup;
  final GameClock _clock;
  final GetDisplayedWeatherDays _getDisplayedWeatherDays;
  final AppLogger _logger;

  /// The inputs of the world time, or `null` if they cannot be had.
  Future<WorldTimeInputs?> call() async {
    final result = await _loadSetup(const NoParams());
    return result.match(
      (failure) {
        _logger.error(
          'World time not available: ${failure.message}',
          error: failure.cause,
        );
        return null;
      },
      (setup) => WorldTimeInputs(
        setup: setup,
        clock: _clock,
        getDisplayedWeatherDays: _getDisplayedWeatherDays,
        logger: _logger,
      ),
    );
  }
}
