import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/data/datasources/world_time_rules_source.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules_read.dart';

import '../../../support/fake_asset_bundle.dart';

const _path = 'assets/data/world_time.json';

Map<String, Object?> good() =>
    jsonDecode(File(_path).readAsStringSync()) as Map<String, Object?>;

Map<String, Object?> part(Map<String, Object?> json, String path) {
  var current = json;
  for (final key in path.split('.')) {
    current = current[key]! as Map<String, Object?>;
  }
  return current;
}

Future<WorldTimeRulesRead> read(Object json) => WorldTimeRulesSource(
  bundle: FakeAssetBundle({
    _path: json is String ? json : jsonEncode(json),
  }),
).load();

Future<WorldTimeRules> realRules() async {
  final read = await WorldTimeRulesSource(
    bundle: FakeAssetBundle({_path: File(_path).readAsStringSync()}),
  ).load();
  return read.rules;
}

List<String> paths(WorldTimeRulesRead read) =>
    read.issues.map((issue) => issue.path).toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the real file (RF-43: checked in CI)', () {
    test('has no issue', () async {
      final read = await WorldTimeRulesSource(
        bundle: FakeAssetBundle({_path: File(_path).readAsStringSync()}),
      ).load();
      expect(read.issues, isEmpty);
    });

    test(
      'gives the seasons of the GDD and 26 countries in the south',
      () async {
        final rules = await realRules();
        expect(rules.seasons.northStarts[Season.spring], const MonthDay(3, 20));
        expect(
          rules.seasons.northStarts[Season.winter],
          const MonthDay(12, 21),
        );
        expect(rules.seasons.southCountries, hasLength(26));
        expect(rules.seasons.southCountries, contains('BR'));
      },
    );

    test('gives the hours as minutes of the day and the colours as '
        'numbers', () async {
      final rules = await realRules();
      final autumn = rules.light.bySeason[Season.autumn]!;
      expect(autumn.sunriseMinute, 8 * 60);
      expect(autumn.sunsetMinute, 19 * 60 + 30);
      expect(autumn.night, const LightPoint(rgb: 0xD5DFFF, intensity: 0.55));
      expect(rules.light.bySeason[Season.winter]!.sunsetMinute, 18 * 60 + 15);
      expect(rules.light.transitionMinutes, 60);
      expect(rules.light.seasonFadeMinutes, 10);
      expect(rules.light.returnFadeSeconds, 1);
    });

    test('gives the weather of every season', () async {
      final rules = await realRules();
      expect(rules.weather.changeFromMinute, 600);
      expect(rules.weather.changeToMinute, 1200);
      expect(rules.weather.fadeMinutes, 10);
      expect(rules.weather.factors[Weather.storm], 0.65);
      final winter = rules.weather.bySeason[Season.winter]!;
      expect(winter.changeProbability, 0.3);
      expect(winter.probabilities[Weather.snow], 0.2);
      expect(winter.probabilities, hasLength(Weather.values.length));
    });

    test('gives the effects', () async {
      final rules = await realRules();
      expect(rules.effects.rain.count, 120);
      expect(rules.effects.storm.count, 260);
      expect(rules.effects.rain.rgb, 0xBFD0DC);
      expect(rules.effects.flash.minSeconds, 8);
      expect(rules.effects.flash.durationMs, 150);
      expect(rules.effects.snow.count, 90);
      expect(rules.effects.fog.opacity, 0.35);
    });
  });

  group('a file that cannot be used at all', () {
    test('if it cannot be read, everything is by default', () async {
      final read = await WorldTimeRulesSource(
        bundle: FakeAssetBundle({}),
      ).load();
      expect(read.rules, WorldTimeDefaults.rules);
      expect(read.issues.single.file, 'world_time.json');
    });

    test('if it is not JSON, everything is by default', () async {
      final result = await read('{ not json');
      expect(result.rules, WorldTimeDefaults.rules);
      expect(result.issues.single.reason, contains('not valid JSON'));
    });

    test('if it is not an object, everything is by default', () async {
      final result = await read('[1, 2]');
      expect(result.rules, WorldTimeDefaults.rules);
      expect(result.issues, hasLength(1));
    });
  });

  group('only the wrong part goes by default', () {
    late WorldTimeRules real;
    setUpAll(() async => real = await realRules());

    for (final section in ['seasons', 'light', 'weather', 'effects']) {
      test('without $section', () async {
        final json = good()..remove(section);
        final result = await read(json);

        expect(paths(result), [section]);
        expect(result.issues.single.file, 'world_time.json');
        final expected = WorldTimeRules(
          seasons: section == 'seasons'
              ? WorldTimeDefaults.seasons
              : real.seasons,
          light: section == 'light' ? WorldTimeDefaults.light : real.light,
          // Without the seasons there is no list of the south: sunny (RF-43).
          weather: section == 'weather' || section == 'seasons'
              ? WorldTimeDefaults.weather
              : real.weather,
          effects: section == 'effects'
              ? WorldTimeDefaults.effects
              : real.effects,
        );
        expect(result.rules, expected);
      });
    }
  });

  group('seasons', () {
    test('without the list of the south, the seasons go by default', () async {
      final json = good();
      part(json, 'seasons').remove('southCountries');
      final result = await read(json);
      expect(paths(result), ['seasons.southCountries']);
      expect(result.rules.seasons, WorldTimeDefaults.seasons);
    });

    test('without the list of the south, the weather is always sunny '
        '(RF-43)', () async {
      final json = good();
      part(json, 'seasons').remove('southCountries');
      final result = await read(json);
      expect(result.rules.weather, WorldTimeDefaults.weather);
    });

    test('a wrong country in the list makes the weather sunny too', () async {
      final json = good();
      part(json, 'seasons')['southCountries'] = ['AR', 'br'];
      final result = await read(json);
      expect(result.rules.weather, WorldTimeDefaults.weather);
    });

    test('a wrong start of a season keeps the weather of the data', () async {
      final json = good();
      final real = await read(good());
      part(json, 'seasons.northStarts')['spring'] = '02-30';
      final result = await read(json);
      expect(result.rules.seasons, WorldTimeDefaults.seasons);
      expect(result.rules.weather, real.rules.weather);
    });

    test('a country that is not two capital letters is an issue', () async {
      final json = good();
      part(json, 'seasons')['southCountries'] = ['AR', 'br', 'ARG', 3];
      final result = await read(json);
      expect(paths(result), [
        'seasons.southCountries[1]',
        'seasons.southCountries[2]',
        'seasons.southCountries[3]',
      ]);
      expect(result.rules.seasons, WorldTimeDefaults.seasons);
    });

    test('a missing season or a day that does not exist is an issue', () async {
      final json = good();
      part(json, 'seasons.northStarts')
        ..remove('summer')
        ..['autumn'] = '02-30'
        ..['winter'] = 'Dec 21';
      final result = await read(json);
      expect(paths(result), [
        'seasons.northStarts.summer',
        'seasons.northStarts.autumn',
        'seasons.northStarts.winter',
      ]);
      expect(result.rules.seasons, WorldTimeDefaults.seasons);
    });

    test('29 February is an issue: it is not there every year', () async {
      final json = good();
      part(json, 'seasons.northStarts')['spring'] = '02-29';
      final result = await read(json);
      expect(paths(result), ['seasons.northStarts.spring']);
      expect(result.rules.seasons, WorldTimeDefaults.seasons);
    });

    test('28 February is a good start', () async {
      final json = good();
      part(json, 'seasons.northStarts')['spring'] = '02-28';
      final result = await read(json);
      expect(result.issues, isEmpty);
      expect(
        result.rules.seasons.northStarts[Season.spring],
        const MonthDay(2, 28),
      );
    });

    test('two seasons that start on the same day are an issue', () async {
      final json = good();
      part(json, 'seasons.northStarts')['summer'] = '03-20';
      final result = await read(json);
      expect(paths(result), ['seasons.northStarts']);
    });
  });

  group('light', () {
    test('a transition that crosses midnight is an issue', () async {
      final json = good();
      part(json, 'light.summer')['sunrise'] = '00:15';
      final result = await read(json);
      expect(paths(result), ['light.summer']);
      expect(result.issues.single.reason, contains('midnight'));
      expect(result.rules.light, WorldTimeDefaults.light);
    });

    test('a dusk that ends after midnight is an issue', () async {
      final json = good();
      part(json, 'light.summer')['sunset'] = '23:45';
      final result = await read(json);
      expect(paths(result), ['light.summer']);
      expect(result.issues.single.reason, contains('midnight'));
    });

    test('a dawn and a dusk that overlap are an issue', () async {
      final json = good();
      part(json, 'light.winter')
        ..['sunrise'] = '12:00'
        ..['sunset'] = '12:30';
      final result = await read(json);
      expect(paths(result), ['light.winter']);
      expect(result.issues.single.reason, contains('overlap'));
    });

    test('a sunrise after the sunset is an issue', () async {
      final json = good();
      part(json, 'light.spring')
        ..['sunrise'] = '20:30'
        ..['sunset'] = '07:30';
      final result = await read(json);
      expect(paths(result), ['light.spring']);
    });

    test('an hour that is not HH:MM is an issue', () async {
      final json = good();
      part(json, 'light.spring')['sunrise'] = '7:30';
      part(json, 'light.autumn')['sunset'] = '24:00';
      final result = await read(json);
      expect(paths(result), ['light.spring.sunrise', 'light.autumn.sunset']);
    });

    test('a colour that is not #RRGGBB is an issue', () async {
      final json = good();
      part(json, 'light.spring.night')['color'] = 'blue';
      part(json, 'light.spring.day')['color'] = '#FFF';
      final result = await read(json);
      expect(paths(result), [
        'light.spring.night.color',
        'light.spring.day.color',
      ]);
    });

    test('an intensity outside 0 to 1 is an issue', () async {
      final json = good();
      part(json, 'light.summer.dusk')['intensity'] = 1.2;
      final result = await read(json);
      expect(paths(result), ['light.summer.dusk.intensity']);
    });

    test('a transition of 0 minutes is an issue', () async {
      final json = good();
      part(json, 'light')['transitionMinutes'] = 0;
      final result = await read(json);
      expect(paths(result), ['light.transitionMinutes']);
    });
  });

  group('weather', () {
    test('probabilities that do not add up to 1 are an issue', () async {
      final json = good();
      part(json, 'weather.spring.probabilities')['sunny'] = 0.5;
      final result = await read(json);
      expect(paths(result), ['weather.spring.probabilities']);
      expect(result.issues.single.reason, contains('add up to 1'));
      expect(result.rules.weather, WorldTimeDefaults.weather);
    });

    test('a sum within 0.001 of 1 is fine', () async {
      final json = good();
      part(json, 'weather.spring.probabilities')['sunny'] = 0.4009;
      final result = await read(json);
      expect(result.issues, isEmpty);
    });

    test('all the probabilities at 0 is an issue', () async {
      final json = good();
      final probabilities = part(json, 'weather.autumn.probabilities');
      for (final key in probabilities.keys) {
        probabilities[key] = 0;
      }
      final result = await read(json);
      expect(paths(result), ['weather.autumn.probabilities']);
    });

    test('snow outside the winter is an issue', () async {
      final json = good();
      final probabilities = part(json, 'weather.spring.probabilities');
      probabilities['snow'] = 0.1;
      probabilities['sunny'] = 0.3;
      final result = await read(json);
      expect(paths(result), ['weather.spring.probabilities.snow']);
      expect(result.issues.single.reason, contains('winter'));
    });

    test('a missing weather is an issue', () async {
      final json = good();
      part(json, 'weather.summer.probabilities').remove('fog');
      final result = await read(json);
      expect(paths(result), ['weather.summer.probabilities.fog']);
    });

    test('a probability or a factor outside 0 to 1 is an issue', () async {
      final json = good();
      part(json, 'weather.winter')['changeProbability'] = 1.5;
      part(json, 'weather.factors')['rain'] = -0.1;
      final result = await read(json);
      expect(paths(result), [
        'weather.factors.rain',
        'weather.winter.changeProbability',
      ]);
    });

    test('a window of change that is empty or not HH:MM is an issue', () async {
      final json = good();
      part(json, 'weather.changeWindow')
        ..['from'] = '20:00'
        ..['to'] = '10:00';
      var result = await read(json);
      expect(paths(result), ['weather.changeWindow']);

      final other = good();
      part(other, 'weather.changeWindow')['from'] = 'ten';
      result = await read(other);
      expect(paths(result), ['weather.changeWindow.from']);
    });
  });

  group('effects', () {
    test('a flash that could happen more than 3 times a second is an issue '
        '(RNF-2)', () async {
      final json = good();
      part(json, 'effects.storm.flash')['minSeconds'] = 0.2;
      final result = await read(json);
      expect(paths(result), ['effects.storm.flash.minSeconds']);
      expect(result.rules.effects, WorldTimeDefaults.effects);
    });

    test(
      'a longest time between flashes below the shortest is an issue',
      () async {
        final json = good();
        part(json, 'effects.storm.flash')['maxSeconds'] = 5;
        final result = await read(json);
        expect(paths(result), ['effects.storm.flash.maxSeconds']);
      },
    );

    test('an opacity outside 0 to 1, a slant out of range or a negative '
        'count is an issue', () async {
      final json = good();
      part(json, 'effects.rain')['opacity'] = 2;
      part(json, 'effects.storm')['angleDegrees'] = 80;
      part(json, 'effects.snow')['flakes'] = -1;
      part(json, 'effects.fog')['color'] = 'grey';
      final result = await read(json);
      expect(paths(result), [
        'effects.rain.opacity',
        'effects.storm.angleDegrees',
        'effects.snow.flakes',
        'effects.fog.color',
      ]);
    });
  });

  test('wrong values in several parts send each of them by default, and '
      'only them', () async {
    final real = await realRules();
    final json = good();
    part(json, 'light.spring.night')['intensity'] = 3;
    part(json, 'effects.fog')['opacity'] = 3;
    final result = await read(json);
    expect(paths(result), [
      'light.spring.night.intensity',
      'effects.fog.opacity',
    ]);
    expect(result.rules.light, WorldTimeDefaults.light);
    expect(result.rules.effects, WorldTimeDefaults.effects);
    expect(result.rules.seasons, real.seasons);
    expect(result.rules.weather, real.weather);
  });
}
