import 'dart:async';
import 'dart:math';

import 'package:flame/components.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_sample.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_conditions.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/effect_mix.dart';
import 'package:querencia/features/world_time/domain/services/flash_scheduler.dart';
import 'package:querencia/features/world_time/domain/services/world_conditions_model.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';

/// Works out, every frame, what is seen of the world time: the season, the
/// light and the weather, and the effects to draw (spec 009, plan 4.6).
///
/// It draws nothing: the layers read [conditions] and [effects]. The world
/// is a function of the hour of the [GameClock] (RF-39), so a jump of the
/// clock is seen at once (RF-44). When the weather day of the hour changes
/// (06:00, a jump, the clock going back or another time zone), it asks for
/// the weather days again and, while they come, goes on with the ones it
/// has (RF-28, RF-29, RF-40, RF-41).
///
/// In pause nothing moves on and there are no flashes; on return the light
/// fades, in real time, from the one shown to the one of the hour seen
/// (RF-38). While a storm is seen, flashes raise the light (RF-31, RNF-2),
/// drawn with the injected [Random].
class WorldTimeController extends Component {
  /// Creates the controller from the [setup] of the map.
  WorldTimeController({
    required WorldTimeSetup setup,
    required this._clock,
    required this._getDisplayedWeatherDays,
    required this._logger,
    Random? random,
  }) : rules = setup.rules,
       _model = WorldConditionsModel(setup.rules),
       _returnFadeSeconds = setup.rules.light.returnFadeSeconds,
       _flashes = FlashScheduler(setup.rules.effects.flash, random ?? Random()),
       _mix = EffectMix(setup.rules.effects),
       _hemisphere = setup.hemisphere.effective,
       _today = setup.today,
       _previous = setup.previous,
       _askedFor = setup.today.date {
    _refresh();
  }

  /// The rules of the world time.
  final WorldTimeRules rules;

  final GameClock _clock;
  final GetDisplayedWeatherDays _getDisplayedWeatherDays;
  final AppLogger _logger;
  final WorldConditionsModel _model;
  final EffectMix _mix;
  final double _returnFadeSeconds;
  final FlashScheduler _flashes;

  Hemisphere _hemisphere;
  WorldOverrides _overrides = WorldOverrides.none;
  WeatherDay _today;
  WeatherDay? _previous;

  /// The weather day of the hour for which the days were last asked for.
  LocalDate _askedFor;
  bool _busy = false;
  int _working = 0;

  late WorldConditions _conditions;
  late EffectLevels _effects;
  late LightSample _light;

  bool _paused = false;

  /// The light shown when the game came back, and the seconds of the fade
  /// back that are left.
  LightSample? _fadeFrom;
  double _fadeLeft = 0;

  /// What is seen of the world now.
  WorldConditions get conditions => _conditions;

  /// How much of each effect is drawn now.
  EffectLevels get effects => _effects;

  /// The light to draw: the one of [conditions], with the fade back after a
  /// pause and the flash of a storm.
  LightSample get light => _light;

  /// Whether a flash is lit.
  bool get flashLit => _flashes.isLit;

  /// Whether the game is in the background or paused.
  bool get paused => _paused;

  /// Stops the world: nothing moves on and a lit flash is put out (RF-38).
  void pause() {
    _paused = true;
    _flashes.reset();
    _light = _conditions.light;
  }

  /// Starts again with a fade back from the light shown to the one of the
  /// hour seen (RF-38).
  void resume() {
    if (!_paused) return;
    _paused = false;
    _fadeFrom = _light;
    _fadeLeft = _returnFadeSeconds;
  }

  /// The hemisphere used.
  Hemisphere get hemisphere => _hemisphere;

  /// The weather and the season forced from the dev tools.
  WorldOverrides get overrides => _overrides;

  /// Forces a weather or a season for what is seen (dev, RF-47). It is seen
  /// from the next frame, without a fade.
  // ignore: use_setters_to_change_properties
  void setOverrides(WorldOverrides overrides) => _overrides = overrides;

  /// Changes the hemisphere used (RF-8). The season and the light change
  /// from the next frame; the weather of the days already had stays.
  // ignore: use_setters_to_change_properties
  void setHemisphere(Hemisphere hemisphere) => _hemisphere = hemisphere;

  @override
  void update(double dt) {
    if (_paused) return;
    final weatherDate = _model.timeline.weatherDateOf(_clock.now());
    if (weatherDate != _askedFor && !_busy) {
      _askedFor = weatherDate;
      unawaited(_loadDays());
    }
    _refresh();
    _shade(dt);
  }

  /// Waits until the weather days being asked for have come. It is for the
  /// tests, which drive the time by hand.
  Future<void> settled() async {
    while (_working > 0) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  void _refresh() {
    _conditions = _model.at(
      _clock.now(),
      _hemisphere,
      today: _today,
      previous: _previous,
      overrides: _overrides,
    );
    _effects = _mix.at(_conditions.blend);
    _light = _conditions.light;
  }

  /// The fade back and the flashes on top of the light of the conditions.
  void _shade(double dt) {
    var light = _conditions.light;
    final from = _fadeFrom;
    if (from != null) {
      _fadeLeft -= dt;
      if (_fadeLeft <= 0 || _returnFadeSeconds <= 0) {
        _fadeFrom = null;
      } else {
        light = LightSample.lerp(
          from,
          light,
          1 - _fadeLeft / _returnFadeSeconds,
        );
      }
    }

    if (_effects.flashes > 0) {
      if (_flashes.advance(dt)) light = light.boosted(_flashes.boost);
    } else if (_flashes.isLit) {
      _flashes.reset();
    }
    _light = light;
  }

  Future<void> _loadDays() async {
    _busy = true;
    _working++;
    try {
      final result = await _getDisplayedWeatherDays(const NoParams());
      result.match(_onFailure, (days) {
        _today = days.today;
        _previous = days.previous;
      });
      // Nothing may escape from a call that nobody awaits: it would be lost.
      // ignore: avoid_catches_without_on_clauses
    } catch (error, stackTrace) {
      _logger.error(
        'The weather days cannot be had, the ones shown stay',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _busy = false;
      _working--;
    }
  }

  void _onFailure(Failure failure) => _logger.error(
    'The weather days cannot be had, the ones shown stay: '
    '${failure.message}',
  );
}
