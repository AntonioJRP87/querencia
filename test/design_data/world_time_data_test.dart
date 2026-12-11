import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/design_data/domain/entities/design_collection.dart';

/// The real `world_time.json` from the disk, with the values approved for
/// spec 009 (GDD section 5 and the table of light of the spec).
void main() {
  late Map<String, Object?> json;

  setUpAll(() {
    json =
        jsonDecode(File('assets/data/world_time.json').readAsStringSync())
            as Map<String, Object?>;
  });

  Map<String, Object?> at(Map<String, Object?> map, String key) =>
      map[key]! as Map<String, Object?>;

  test('it is not a collection checked when the app starts (D-6)', () {
    expect(
      DesignCollection.values.map((collection) => collection.baseName),
      isNot(contains('world_time')),
    );
  });

  group('seasons', () {
    test('the starts in the north are the ones of the GDD', () {
      expect(at(at(json, 'seasons'), 'northStarts'), {
        'spring': '03-20',
        'summer': '06-21',
        'autumn': '09-23',
        'winter': '12-21',
      });
    });

    test('the south has the approved countries, Brazil and Peru included', () {
      final countries = (at(json, 'seasons')['southCountries']! as List)
          .cast<String>();
      expect(countries, hasLength(26));
      expect(countries, containsAll(['BR', 'PE', 'AR', 'AU', 'NZ', 'ZA']));
      expect(countries, isNot(contains('EC')));
      expect(countries.toSet(), hasLength(countries.length));
    });
  });

  group('light', () {
    test('transitions of 60 minutes and fades of 10 minutes and 1 second', () {
      final light = at(json, 'light');
      expect(light['transitionMinutes'], 60);
      expect(light['seasonFadeMinutes'], 10);
      expect(light['returnFadeSeconds'], 1);
    });

    test('sunrise and sunset are the new hours of the GDD', () {
      final light = at(json, 'light');
      final hours = {
        for (final season in ['spring', 'summer', 'autumn', 'winter'])
          season: (at(light, season)['sunrise'], at(light, season)['sunset']),
      };
      expect(hours, {
        'spring': ('07:30', '20:30'),
        'summer': ('06:45', '21:30'),
        'autumn': ('08:00', '19:30'),
        'winter': ('08:30', '18:15'),
      });
    });

    test('the points of light are the ones proposed in the spec', () {
      final autumn = at(at(json, 'light'), 'autumn');
      expect(at(autumn, 'night'), {'color': '#D5DFFF', 'intensity': 0.55});
      expect(at(autumn, 'dawn'), {'color': '#FFEFE2', 'intensity': 0.92});
      expect(at(autumn, 'day'), {'color': '#FFFFFF', 'intensity': 1.0});
      expect(at(autumn, 'dusk'), {'color': '#FFE4E7', 'intensity': 0.89});
    });
  });

  group('weather', () {
    test('the factors of the light are the approved ones', () {
      expect(at(at(json, 'weather'), 'factors'), {
        'sunny': 1.0,
        'cloudy': 0.85,
        'fog': 0.85,
        'snow': 0.9,
        'rain': 0.75,
        'storm': 0.65,
      });
    });

    test('the change is possible from 10:00 to 20:00 and fades in 10 '
        'minutes', () {
      final weather = at(json, 'weather');
      expect(weather['fadeMinutes'], 10);
      expect(at(weather, 'changeWindow'), {'from': '10:00', 'to': '20:00'});
    });

    test('the probabilities are the table of the GDD and the change is '
        '0.3', () {
      final weather = at(json, 'weather');
      const table = {
        'spring': [0.40, 0.25, 0.20, 0.05, 0.0, 0.10],
        'summer': [0.60, 0.15, 0.08, 0.12, 0.0, 0.05],
        'autumn': [0.30, 0.25, 0.25, 0.05, 0.0, 0.15],
        'winter': [0.25, 0.25, 0.15, 0.0, 0.20, 0.15],
      };
      const order = ['sunny', 'cloudy', 'rain', 'storm', 'snow', 'fog'];
      for (final MapEntry(key: season, value: row) in table.entries) {
        final entry = at(weather, season);
        expect(entry['changeProbability'], 0.3, reason: season);
        final probabilities = at(entry, 'probabilities');
        expect(
          [for (final name in order) (probabilities[name]! as num).toDouble()],
          row,
          reason: season,
        );
        final sum = row.fold<double>(0, (a, b) => a + b);
        expect(sum, closeTo(1, 0.001), reason: season);
      }
    });
  });

  group('effects', () {
    test('the storm flashes every 8 to 25 s, for 150 ms, with +40 %', () {
      expect(at(at(at(json, 'effects'), 'storm'), 'flash'), {
        'minSeconds': 8,
        'maxSeconds': 25,
        'durationMs': 150,
        'boost': 0.4,
      });
    });

    test('snow is never pure white', () {
      expect(at(at(json, 'effects'), 'snow')['color'], isNot('#FFFFFF'));
    });
  });
}
