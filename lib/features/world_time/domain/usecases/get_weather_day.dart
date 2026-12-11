import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_failures.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';
import 'package:querencia/features/world_time/domain/services/season_calendar.dart';
import 'package:querencia/features/world_time/domain/services/weather_calculator.dart';
import 'package:querencia/features/world_time/domain/services/weather_timeline.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';

/// A weather day and whether it was already resolved.
class ResolvedWeatherDay extends Equatable {
  /// Creates the result.
  const ResolvedWeatherDay({required this.day, required this.wasStored});

  /// The weather day.
  final WeatherDay day;

  /// Whether it was already resolved before this call.
  final bool wasStored;

  @override
  List<Object?> get props => [day, wasStored];
}

/// The weather of one weather day, for the garden and any feature that asks
/// (spec 009, RF-23 to RF-27).
///
/// Only the days from the creation of the game to the weather day of the
/// hour seen, and not further back than the days kept (`maxCatchUpDays` of
/// the time rules), can be asked; any other gives an [OutOfRangeFailure]
/// without working out or storing anything. A day already resolved is given
/// as it was; one that is not is worked out with the seed, the date and the
/// season of the hemisphere of now, stored, and the days too old pruned.
class GetWeatherDay implements UseCase<ResolvedWeatherDay, LocalDate> {
  /// Creates the use case.
  GetWeatherDay({
    required this._repository,
    required this._clock,
    required WorldTimeRules rules,
    required this._timeRules,
    required this._getHemisphere,
  }) : _calculator = WeatherCalculator(rules.weather),
       _calendar = SeasonCalendar(rules.seasons.northStarts),
       _timeline = WeatherTimeline(rules.weather);

  final WorldTimeRepository _repository;
  final GameClock _clock;
  final TimeRules _timeRules;
  final GetHemisphere _getHemisphere;
  final WeatherCalculator _calculator;
  final SeasonCalendar _calendar;
  final WeatherTimeline _timeline;

  @override
  Future<Either<Failure, ResolvedWeatherDay>> call(LocalDate params) async {
    final read = await _repository.getGameSave();
    return read.match((failure) async => left(failure), (save) async {
      if (save == null) return left(const MissingGameSaveFailure());
      final reason = _outOfRange(params, save);
      if (reason != null) return left(OutOfRangeFailure(params, reason));

      final stored = await _repository.getWeatherDay(params);
      return stored.match((failure) async => left(failure), (day) async {
        if (day != null) {
          return right(ResolvedWeatherDay(day: day, wasStored: true));
        }
        return _resolve(params, save);
      });
    });
  }

  /// The first weather day that is kept, seen from [current].
  LocalDate _firstKept(LocalDate current) => LocalDate.fromDayNumber(
    current.dayNumber - _timeRules.maxCatchUpDays,
  );

  /// The weather day of now. If the clock went back before the creation of
  /// the game, the weather day of the creation (RF-41).
  LocalDate _current(LocalDate created) {
    final seen = _timeline.weatherDateOf(_clock.now());
    return seen.isBefore(created) ? created : seen;
  }

  OutOfRangeReason? _outOfRange(LocalDate date, GameSave save) {
    final created = _timeline.weatherDateOf(save.createdAt);
    final current = _current(created);
    if (date.isAfter(current)) return OutOfRangeReason.future;
    if (date.isBefore(created)) return OutOfRangeReason.beforeCreation;
    if (date.isBefore(_firstKept(current))) return OutOfRangeReason.tooOld;
    return null;
  }

  Future<Either<Failure, ResolvedWeatherDay>> _resolve(
    LocalDate date,
    GameSave save,
  ) async {
    final hemisphere = await _getHemisphere(const NoParams());
    // GetHemisphere never fails; the north is the same fallback it uses.
    final effective = hemisphere.match(
      (_) => Hemisphere.north,
      (info) => info.effective,
    );
    final day = _calculator.compute(
      seed: save.seed,
      date: date,
      season: _calendar.seasonOf(date, effective),
    );
    final saved = await _repository.saveWeatherDay(day);
    return saved.match((failure) async => left(failure), (stored) async {
      final created = _timeline.weatherDateOf(save.createdAt);
      // A failure to prune is logged by the repository; the day is right.
      await _repository.pruneWeatherDaysBefore(
        _firstKept(_current(created)),
      );
      return right(ResolvedWeatherDay(day: stored, wasStored: false));
    });
  }
}
