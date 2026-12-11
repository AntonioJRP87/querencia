import 'package:flutter/services.dart';
import 'package:querencia/features/design_data/data/datasources/rules_file_reader.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules_read.dart';

/// Reads `world_time.json` (spec 009, RF-43).
///
/// Unlike the other rules, a wrong file does not stop the game: each of its
/// four parts (seasons, light, weather, effects) is checked on its own, and a
/// part with any problem is replaced by its part of [WorldTimeDefaults]. The
/// problems come back to be logged.
class WorldTimeRulesSource {
  /// Creates the source, reading from [bundle] or from the app bundle.
  WorldTimeRulesSource({AssetBundle? bundle})
    : _reader = RulesFileReader(fileName: fileName, bundle: bundle);

  /// Name of the file.
  static const fileName = 'world_time.json';

  /// Path of the file in the app bundle.
  static const assetPath = 'assets/data/$fileName';

  /// Sum of the probabilities of a season, give or take this.
  static const probabilityTolerance = 0.001;

  /// Shortest time between two flashes: at most 3 a second (RNF-2).
  static const double minFlashSeconds = 1 / 3;

  /// Largest slant of the drops from the vertical, in degrees.
  static const maxAngleDegrees = 60.0;

  final RulesFileReader _reader;

  /// Reads the file.
  Future<WorldTimeRulesRead> load() async {
    final read = await _reader.read();
    return read.match(
      (failure) => WorldTimeRulesRead(
        rules: WorldTimeDefaults.rules,
        issues: failure is DesignDataFailure ? failure.issues : const [],
      ),
      (fields) {
        final seasons = _part(fields, _seasons, WorldTimeDefaults.seasons);
        final light = _part(fields, _light, WorldTimeDefaults.light);
        final weather = _part(fields, _weather, WorldTimeDefaults.weather);
        final effects = _part(fields, _effects, WorldTimeDefaults.effects);
        return WorldTimeRulesRead(
          rules: WorldTimeRules(
            seasons: seasons,
            light: light,
            // Without a good list of the south the weather is sunny (RF-43).
            weather: _southListIsWrong(fields)
                ? WorldTimeDefaults.weather
                : weather,
            effects: effects,
          ),
          issues: List.unmodifiable(fields.issues),
        );
      },
    );
  }

  static const _southListPath = 'seasons.southCountries';

  /// Whether the list of the south is missing or wrong, also when the whole
  /// seasons part is missing.
  bool _southListIsWrong(RulesFields fields) => fields.issues.any(
    (issue) => issue.path == 'seasons' || issue.path.startsWith(_southListPath),
  );

  /// Reads one part with [read]; if it adds any issue, gives [byDefault].
  T _part<T>(
    RulesFields fields,
    T? Function(RulesFields fields) read,
    T byDefault,
  ) {
    final before = fields.issues.length;
    final value = read(fields);
    if (value == null || fields.issues.length != before) return byDefault;
    return value;
  }

  // Seasons.

  SeasonRules? _seasons(RulesFields root) {
    final fields = root.nested('seasons');
    if (fields == null) return null;

    final starts = <Season, MonthDay>{};
    final startFields = fields.nested('northStarts');
    if (startFields != null) {
      for (final season in Season.values) {
        final day = _monthDay(startFields, season.name);
        if (day != null) starts[season] = day;
      }
      if (starts.length == Season.values.length &&
          starts.values.toSet().length != starts.length) {
        fields.issue(
          'northStarts',
          'must have a different day for each season',
        );
      }
    }

    final countries = <String>{};
    final list = fields.list('southCountries');
    if (list != null) {
      for (var i = 0; i < list.length; i++) {
        final code = list[i];
        if (code is String && _country.hasMatch(code)) {
          countries.add(code);
        } else {
          fields.issue(
            'southCountries[$i]',
            'must be a country code of two capital letters',
          );
        }
      }
    }

    if (starts.length != Season.values.length || list == null) return null;
    return SeasonRules(northStarts: starts, southCountries: countries);
  }

  static final _country = RegExp(r'^[A-Z]{2}$');
  static final _monthDayText = RegExp(r'^(\d{2})-(\d{2})$');

  MonthDay? _monthDay(RulesFields fields, String key) {
    final text = fields.nonEmptyString(key);
    if (text == null) return null;
    final match = _monthDayText.firstMatch(text);
    if (match != null) {
      final month = int.parse(match.group(1)!);
      final day = int.parse(match.group(2)!);
      // A year that is not a leap year: a season cannot start on 29
      // February, which is not there every year.
      final date = DateTime.utc(2027, month, day);
      if (month >= 1 && month <= 12 && date.month == month && date.day == day) {
        return MonthDay(month, day);
      }
    }
    fields.issue(key, 'must be a day of every year (not 29 February), MM-DD');
    return null;
  }

  // Light.

  LightRules? _light(RulesFields root) {
    final fields = root.nested('light');
    if (fields == null) return null;

    final transition = fields.positiveInt('transitionMinutes');
    final seasonFade = fields.nonNegativeInt('seasonFadeMinutes');
    final returnFade = fields.nonNegativeNumber('returnFadeSeconds');

    final bySeason = <Season, SeasonLight>{};
    for (final season in Season.values) {
      final light = _seasonLight(fields, season, transition);
      if (light != null) bySeason[season] = light;
    }

    if (transition == null ||
        seasonFade == null ||
        returnFade == null ||
        bySeason.length != Season.values.length) {
      return null;
    }
    return LightRules(
      transitionMinutes: transition,
      seasonFadeMinutes: seasonFade,
      returnFadeSeconds: returnFade,
      bySeason: bySeason,
    );
  }

  SeasonLight? _seasonLight(
    RulesFields light,
    Season season,
    int? transition,
  ) {
    final fields = light.nested(season.name);
    if (fields == null) return null;

    final sunrise = _minuteOfDay(fields, 'sunrise');
    final sunset = _minuteOfDay(fields, 'sunset');
    final night = _lightPoint(fields, 'night');
    final dawn = _lightPoint(fields, 'dawn');
    final day = _lightPoint(fields, 'day');
    final dusk = _lightPoint(fields, 'dusk');

    if (sunrise != null && sunset != null && transition != null) {
      final problem = _hoursProblem(sunrise, sunset, transition / 2);
      if (problem != null) light.issue(season.name, problem);
    }

    if (sunrise == null ||
        sunset == null ||
        night == null ||
        dawn == null ||
        day == null ||
        dusk == null) {
      return null;
    }
    return SeasonLight(
      sunriseMinute: sunrise,
      sunsetMinute: sunset,
      night: night,
      dawn: dawn,
      day: day,
      dusk: dusk,
    );
  }

  /// What is wrong with a dawn centred on [sunrise] and a dusk centred on
  /// [sunset], each lasting twice [half]; `null` if nothing.
  String? _hoursProblem(int sunrise, int sunset, double half) {
    if (sunrise - half < 0 || sunset + half > Duration.minutesPerDay) {
      return 'the dawn and the dusk must not cross midnight';
    }
    if (sunrise >= sunset) return 'the sunrise must be before the sunset';
    if (sunrise + half > sunset - half) {
      return 'the dawn and the dusk must not overlap';
    }
    return null;
  }

  LightPoint? _lightPoint(RulesFields season, String key) {
    final fields = season.nested(key);
    if (fields == null) return null;
    final rgb = _color(fields, 'color');
    final intensity = fields.fromZeroToOne('intensity');
    if (rgb == null || intensity == null) return null;
    return LightPoint(rgb: rgb, intensity: intensity);
  }

  // Weather.

  WeatherRules? _weather(RulesFields root) {
    final fields = root.nested('weather');
    if (fields == null) return null;

    final fade = fields.nonNegativeInt('fadeMinutes');

    int? from;
    int? to;
    final window = fields.nested('changeWindow');
    if (window != null) {
      from = _minuteOfDay(window, 'from');
      to = _minuteOfDay(window, 'to');
      if (from != null && to != null && from >= to) {
        fields.issue('changeWindow', '"from" must be before "to"');
      }
    }

    final factors = <Weather, double>{};
    final factorFields = fields.nested('factors');
    if (factorFields != null) {
      for (final weather in Weather.values) {
        final factor = factorFields.fromZeroToOne(weather.name);
        if (factor != null) factors[weather] = factor;
      }
    }

    final bySeason = <Season, SeasonWeather>{};
    for (final season in Season.values) {
      final weather = _seasonWeather(fields, season);
      if (weather != null) bySeason[season] = weather;
    }

    if (fade == null ||
        from == null ||
        to == null ||
        factors.length != Weather.values.length ||
        bySeason.length != Season.values.length) {
      return null;
    }
    return WeatherRules(
      fadeMinutes: fade,
      changeFromMinute: from,
      changeToMinute: to,
      factors: factors,
      bySeason: bySeason,
    );
  }

  SeasonWeather? _seasonWeather(RulesFields weather, Season season) {
    final fields = weather.nested(season.name);
    if (fields == null) return null;

    final change = fields.fromZeroToOne('changeProbability');

    final probabilities = <Weather, double>{};
    final probabilityFields = fields.nested('probabilities');
    if (probabilityFields != null) {
      for (final kind in Weather.values) {
        final probability = probabilityFields.fromZeroToOne(kind.name);
        if (probability == null) continue;
        if (kind == Weather.snow &&
            season != Season.winter &&
            probability > 0) {
          probabilityFields.issue(kind.name, 'must be 0 outside the winter');
          continue;
        }
        probabilities[kind] = probability;
      }
      if (probabilities.length == Weather.values.length) {
        final sum = probabilities.values.fold<double>(0, (a, b) => a + b);
        if ((sum - 1).abs() > probabilityTolerance) {
          fields.issue(
            'probabilities',
            'must add up to 1 (they add up to $sum)',
          );
        }
      }
    }

    if (change == null || probabilities.length != Weather.values.length) {
      return null;
    }
    return SeasonWeather(
      changeProbability: change,
      probabilities: probabilities,
    );
  }

  // Effects.

  EffectRules? _effects(RulesFields root) {
    final fields = root.nested('effects');
    if (fields == null) return null;

    final rain = _rain(fields.nested('rain'));
    final stormFields = fields.nested('storm');
    final storm = _rain(stormFields);
    final flash = _flash(stormFields);
    final snow = _snow(fields);
    final fog = _fog(fields);

    if (rain == null ||
        storm == null ||
        flash == null ||
        snow == null ||
        fog == null) {
      return null;
    }
    return EffectRules(
      rain: rain,
      storm: storm,
      flash: flash,
      snow: snow,
      fog: fog,
    );
  }

  /// The drops of [fields]; their absence was already an issue.
  RainEffect? _rain(RulesFields? fields) {
    if (fields == null) return null;
    final count = fields.nonNegativeInt('drops');
    final speed = fields.nonNegativeNumber('speedDp');
    final angle = fields.numberFromTo(
      'angleDegrees',
      min: -maxAngleDegrees,
      max: maxAngleDegrees,
    );
    final opacity = fields.fromZeroToOne('opacity');
    final rgb = _color(fields, 'color');
    if (count == null ||
        speed == null ||
        angle == null ||
        opacity == null ||
        rgb == null) {
      return null;
    }
    return RainEffect(
      count: count,
      speedDp: speed,
      angleDegrees: angle,
      opacity: opacity,
      rgb: rgb,
    );
  }

  /// The flashes of [storm]; its absence was already an issue of the storm.
  FlashRules? _flash(RulesFields? storm) {
    if (storm == null) return null;
    final fields = storm.nested('flash');
    if (fields == null) return null;

    var min = fields.nonNegativeNumber('minSeconds');
    if (min != null && min < minFlashSeconds) {
      fields.issue(
        'minSeconds',
        'must be 1/3 or more: at most 3 flashes a second (RNF-2)',
      );
      min = null;
    }
    var max = fields.nonNegativeNumber('maxSeconds');
    if (max != null && min != null && max < min) {
      fields.issue('maxSeconds', 'must not be below minSeconds');
      max = null;
    }
    final duration = fields.positiveInt('durationMs');
    final boost = fields.fromZeroToOne('boost');
    if (min == null || max == null || duration == null || boost == null) {
      return null;
    }
    return FlashRules(
      minSeconds: min,
      maxSeconds: max,
      durationMs: duration,
      boost: boost,
    );
  }

  SnowEffect? _snow(RulesFields effects) {
    final fields = effects.nested('snow');
    if (fields == null) return null;
    final count = fields.nonNegativeInt('flakes');
    final speed = fields.nonNegativeNumber('speedDp');
    final sway = fields.nonNegativeNumber('swayDp');
    final opacity = fields.fromZeroToOne('opacity');
    final rgb = _color(fields, 'color');
    if (count == null ||
        speed == null ||
        sway == null ||
        opacity == null ||
        rgb == null) {
      return null;
    }
    return SnowEffect(
      count: count,
      speedDp: speed,
      swayDp: sway,
      opacity: opacity,
      rgb: rgb,
    );
  }

  FogEffect? _fog(RulesFields effects) {
    final fields = effects.nested('fog');
    if (fields == null) return null;
    final rgb = _color(fields, 'color');
    final opacity = fields.fromZeroToOne('opacity');
    final bandOpacity = fields.fromZeroToOne('bandOpacity');
    final bandSpeed = fields.nonNegativeNumber('bandSpeedDp');
    if (rgb == null ||
        opacity == null ||
        bandOpacity == null ||
        bandSpeed == null) {
      return null;
    }
    return FogEffect(
      rgb: rgb,
      opacity: opacity,
      bandOpacity: bandOpacity,
      bandSpeedDp: bandSpeed,
    );
  }

  // Values in text.

  static final _hour = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');
  static final _hex = RegExp(r'^#[0-9A-Fa-f]{6}$');

  /// An hour `HH:MM` as the minute of the day.
  int? _minuteOfDay(RulesFields fields, String key) {
    final text = fields.nonEmptyString(key);
    if (text == null) return null;
    final match = _hour.firstMatch(text);
    if (match == null) {
      fields.issue(key, 'must be an hour HH:MM from 00:00 to 23:59');
      return null;
    }
    return int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
  }

  /// A colour `#RRGGBB` as `0xRRGGBB`.
  int? _color(RulesFields fields, String key) {
    final text = fields.nonEmptyString(key);
    if (text == null) return null;
    if (!_hex.hasMatch(text)) {
      fields.issue(key, 'must be a colour #RRGGBB');
      return null;
    }
    return int.parse(text.substring(1), radix: 16);
  }
}
