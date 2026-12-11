import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';

/// What a map game needs to show the world time (spec 009): the setup
/// loaded by the screen, the clock of the game, the use case that gives the
/// weather days when the weather day changes, the logger and, for the
/// tests, the [Random] of the effects. Two are equal when they hold the same
/// things, so a screen state that carries them compares by value.
class WorldTimeInputs extends Equatable {
  /// Creates the inputs.
  const WorldTimeInputs({
    required this.setup,
    required this.clock,
    required this.getDisplayedWeatherDays,
    required this.logger,
    this.random,
  });

  /// The rules, the hemisphere, the game save and the weather days.
  final WorldTimeSetup setup;

  /// The clock of the game: the only source of the hour (RF-39).
  final GameClock clock;

  /// Gives the weather days of the hour seen.
  final GetDisplayedWeatherDays getDisplayedWeatherDays;

  /// Where what goes wrong is recorded.
  final AppLogger logger;

  /// The chance of the drops, the flakes and the flashes; a new one if
  /// `null`.
  final Random? random;

  @override
  List<Object?> get props => [
    setup,
    clock,
    getDisplayedWeatherDays,
    logger,
    random,
  ];
}
