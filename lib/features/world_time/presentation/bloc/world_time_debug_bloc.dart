import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/day_light.dart';
import 'package:querencia/features/world_time/domain/services/season_calendar.dart';
import 'package:querencia/features/world_time/domain/services/weather_timeline.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/save_hemisphere_preference.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_event.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_state.dart';

export 'package:querencia/features/world_time/presentation/bloc/world_time_debug_event.dart';
export 'package:querencia/features/world_time/presentation/bloc/world_time_debug_state.dart';

/// The section of the world time of the debug menu (spec 009, RF-45 to
/// RF-47). Only the dev flavor has it (RF-48).
///
/// It reads the hemisphere, the region, the time zone, the weather day of
/// now, the season, the sun and the phase of the light, saves the preference
/// of hemisphere and keeps what is forced. What is forced lives only in the
/// state: it is not saved, no day is resolved for it and it does not change
/// the weather days (RF-47). The maps take it from the state.
class WorldTimeDebugBloc
    extends Bloc<WorldTimeDebugEvent, WorldTimeDebugState> {
  /// Creates the bloc.
  WorldTimeDebugBloc({
    required this._getHemisphere,
    required this._saveHemispherePreference,
    required this._getDisplayedWeatherDays,
    required WorldTimeRules rules,
    required this._clock,
    required this._logger,
  }) : _calendar = SeasonCalendar(rules.seasons.northStarts),
       _dayLight = DayLight(rules.light),
       _timeline = WeatherTimeline(rules.weather),
       _rules = rules,
       super(const WorldTimeDebugLoading()) {
    on<WorldTimeDebugOpened>(_onOpened);
    on<WorldTimeDebugRefreshed>(_onRefreshed);
    on<HemispherePreferenceSelected>(_onPreferenceSelected);
    on<WeatherForced>(_onWeatherForced);
    on<SeasonForced>(_onSeasonForced);
  }

  final GetHemisphere _getHemisphere;
  final SaveHemispherePreference _saveHemispherePreference;
  final GetDisplayedWeatherDays _getDisplayedWeatherDays;
  final WorldTimeRules _rules;
  final GameClock _clock;
  final AppLogger _logger;
  final SeasonCalendar _calendar;
  final DayLight _dayLight;
  final WeatherTimeline _timeline;

  static const _noHemisphere = HemisphereInfo(
    preference: null,
    effective: Hemisphere.north,
    regionCode: null,
  );

  HemisphereInfo _info = _noHemisphere;
  WeatherDay? _today;
  LocalDate? _askedFor;
  WorldOverrides _overrides = WorldOverrides.none;
  bool _failed = false;

  Future<void> _onOpened(
    WorldTimeDebugOpened event,
    Emitter<WorldTimeDebugState> emit,
  ) async {
    await _readHemisphere();
    await _readDays();
    emit(_ready());
  }

  Future<void> _onRefreshed(
    WorldTimeDebugRefreshed event,
    Emitter<WorldTimeDebugState> emit,
  ) async {
    // Nothing to refresh until the section has been read.
    if (state is! WorldTimeDebugReady) return;
    if (_timeline.weatherDateOf(_clock.now()) != _askedFor) await _readDays();
    emit(_ready());
  }

  Future<void> _onPreferenceSelected(
    HemispherePreferenceSelected event,
    Emitter<WorldTimeDebugState> emit,
  ) async {
    final saved = await _saveHemispherePreference(event.preference);
    final failure = saved.getLeft().toNullable();
    if (failure != null) {
      _logger.error(
        'The preference of hemisphere cannot be saved: ${failure.message}',
        error: failure.cause,
      );
      _failed = true;
    } else {
      _failed = false;
      await _readHemisphere();
    }
    if (state is WorldTimeDebugReady) emit(_ready());
  }

  void _onWeatherForced(
    WeatherForced event,
    Emitter<WorldTimeDebugState> emit,
  ) {
    _overrides = WorldOverrides(
      weather: event.weather,
      season: _overrides.season,
    );
    if (state is WorldTimeDebugReady) emit(_ready());
  }

  void _onSeasonForced(SeasonForced event, Emitter<WorldTimeDebugState> emit) {
    _overrides = WorldOverrides(
      weather: _overrides.weather,
      season: event.season,
    );
    if (state is WorldTimeDebugReady) emit(_ready());
  }

  Future<void> _readHemisphere() async {
    final read = await _getHemisphere(const NoParams());
    read.match(
      (failure) => _logger.error(
        'The hemisphere cannot be read: ${failure.message}',
        error: failure.cause,
      ),
      (info) => _info = info,
    );
  }

  Future<void> _readDays() async {
    _askedFor = _timeline.weatherDateOf(_clock.now());
    final read = await _getDisplayedWeatherDays(const NoParams());
    read.match((failure) {
      _logger.error(
        'The weather day of now cannot be had: ${failure.message}',
        error: failure.cause,
      );
      _today = null;
    }, (days) => _today = days.today);
  }

  WorldTimeDebugReady _ready() {
    final now = _clock.now();
    final date = LocalDate.of(now);
    final season = _calendar.bounds(date, _info.effective);
    final light = _rules.light.bySeason[season.season]!;
    return WorldTimeDebugReady(
      info: _info,
      timeZone: now.timeZoneName,
      todayDay: _today,
      // A day that is had is stored: showing it resolves it (RF-24).
      isResolved: _today != null,
      conditions: WorldTimeDebugConditions(
        season: season,
        sunriseMinute: light.sunriseMinute,
        sunsetMinute: light.sunsetMinute,
        phase: _dayLight.phaseAt(
          _timeline.elapsedMinutes(now, date),
          season.season,
        ),
      ),
      overrides: _overrides,
      failed: _failed,
    );
  }
}
