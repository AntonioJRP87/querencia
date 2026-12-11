import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';
import 'package:querencia/features/world_time/domain/services/season_calendar.dart';
import 'package:querencia/features/world_time/domain/services/weather_timeline.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';

/// What a map needs to show the seasons, the light and the weather.
class WorldTimeSetup extends Equatable {
  /// Creates the setup.
  const WorldTimeSetup({
    required this.rules,
    required this.hemisphere,
    required this.gameSave,
    required this.today,
    required this.previous,
  });

  /// The rules, each wrong part by default.
  final WorldTimeRules rules;

  /// The hemisphere used and where it comes from.
  final HemisphereInfo hemisphere;

  /// The game save.
  final GameSave gameSave;

  /// The weather day of the hour seen.
  final WeatherDay today;

  /// The weather day before, if there is one.
  final WeatherDay? previous;

  @override
  List<Object?> get props => [rules, hemisphere, gameSave, today, previous];
}

/// Everything a map needs to show the world time (spec 009, RF-8, RF-39,
/// RF-43). It never fails, so a map never shows an error because of the
/// light: what cannot be had is replaced by its default and logged.
class LoadWorldTimeSetup implements UseCase<WorldTimeSetup, NoParams> {
  /// Creates the use case with the rules already loaded.
  LoadWorldTimeSetup({
    required this._rules,
    required this._getHemisphere,
    required this._repository,
    required this._getDisplayedWeatherDays,
    required this._clock,
    required this._logger,
  }) : _calendar = SeasonCalendar(_rules.seasons.northStarts),
       _timeline = WeatherTimeline(_rules.weather);

  final WorldTimeRules _rules;
  final GetHemisphere _getHemisphere;
  final WorldTimeRepository _repository;
  final GetDisplayedWeatherDays _getDisplayedWeatherDays;
  final GameClock _clock;
  final AppLogger _logger;
  final SeasonCalendar _calendar;
  final WeatherTimeline _timeline;

  @override
  Future<Either<Failure, WorldTimeSetup>> call(NoParams params) async {
    final now = _clock.now();
    final hemisphere = (await _getHemisphere(const NoParams())).getOrElse(
      (_) => const HemisphereInfo(
        preference: null,
        effective: Hemisphere.north,
        regionCode: null,
      ),
    );

    final save = (await _repository.getGameSave()).toNullable();
    final gameSave = save ?? GameSave(seed: 0, createdAt: now);
    if (save == null) {
      _logger.info('No game save for the weather: using a stand-in');
    }

    final days = (await _getDisplayedWeatherDays(const NoParams())).match(
      (failure) {
        _logger.info(
          'The weather days cannot be had, showing a sunny day: '
          '${failure.message}',
        );
        return null;
      },
      (days) => days,
    );
    final date = _timeline.weatherDateOf(now);

    return right(
      WorldTimeSetup(
        rules: _rules,
        hemisphere: hemisphere,
        gameSave: gameSave,
        today:
            days?.today ??
            WeatherDay(
              date: date,
              season: _calendar.seasonOf(date, hemisphere.effective),
              morning: Weather.sunny,
            ),
        previous: days?.previous,
      ),
    );
  }
}
