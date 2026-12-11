import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_failures.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';
import 'package:querencia/features/world_time/domain/services/weather_timeline.dart';
import 'package:querencia/features/world_time/domain/usecases/get_weather_day.dart';

/// The weather days that the world shows at an hour: the one of the hour
/// and the one before (to fade from at 06:00).
class DisplayedWeatherDays extends Equatable {
  /// Creates the days.
  const DisplayedWeatherDays({required this.today, required this.previous});

  /// The weather day of the hour seen.
  final WeatherDay today;

  /// The weather day before; `null` on the day the game was created, or if
  /// it cannot be had.
  final WeatherDay? previous;

  @override
  List<Object?> get props => [today, previous];
}

/// The weather days to show at the hour of the clock (spec 009, RF-24,
/// RF-28, RF-39, RF-40, RF-41): both are resolved and stored. If the hour is
/// before the creation of the game, the day of the creation, logged.
///
/// The hour comes from the same clock as in [GetWeatherDay], so that both
/// agree on which day is today.
class GetDisplayedWeatherDays
    implements UseCase<DisplayedWeatherDays, NoParams> {
  /// Creates the use case.
  GetDisplayedWeatherDays({
    required this._getWeatherDay,
    required this._repository,
    required WorldTimeRules rules,
    required this._clock,
    required this._logger,
  }) : _timeline = WeatherTimeline(rules.weather);

  final GetWeatherDay _getWeatherDay;
  final WorldTimeRepository _repository;
  final GameClock _clock;
  final AppLogger _logger;
  final WeatherTimeline _timeline;

  @override
  Future<Either<Failure, DisplayedWeatherDays>> call(NoParams params) async {
    final read = await _repository.getGameSave();
    return read.match((failure) async => left(failure), (save) async {
      if (save == null) return left(const MissingGameSaveFailure());
      final created = _timeline.weatherDateOf(save.createdAt);
      final now = _clock.now();
      var date = _timeline.weatherDateOf(now);
      if (date.isBefore(created)) {
        _logger.info(
          'The hour seen ($now) is before the creation of the game: '
          'showing the weather of $created',
        );
        date = created;
      }

      final today = await _getWeatherDay(date);
      return today.match((failure) async => left(failure), (today) async {
        if (!date.isAfter(created)) {
          return right(DisplayedWeatherDays(today: today.day, previous: null));
        }
        final previous = await _getWeatherDay(date.previous);
        return right(
          DisplayedWeatherDays(
            today: today.day,
            previous: previous.toNullable()?.day,
          ),
        );
      });
    });
  }
}
