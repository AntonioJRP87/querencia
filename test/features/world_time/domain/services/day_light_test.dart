import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/light_sample.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/day_light.dart';

// Four points that differ in every component, so that a mix of the wrong
// two shows.
const _night = LightPoint(rgb: 0x204080, intensity: 0.5);
const _dawn = LightPoint(rgb: 0xFF8000, intensity: 0.9);
const _day = LightPoint(rgb: 0xFFFFFF, intensity: 1);
const _dusk = LightPoint(rgb: 0xC04020, intensity: 0.8);

/// The hours of the GDD (§5): the middle of each transition.
const Map<Season, ({int sunrise, int sunset})> _hours = {
  Season.spring: (sunrise: 7 * 60 + 30, sunset: 20 * 60 + 30),
  Season.summer: (sunrise: 6 * 60 + 45, sunset: 21 * 60 + 30),
  Season.autumn: (sunrise: 8 * 60, sunset: 19 * 60 + 30),
  Season.winter: (sunrise: 8 * 60 + 30, sunset: 18 * 60 + 15),
};

final _rules = LightRules(
  transitionMinutes: 60,
  seasonFadeMinutes: 10,
  returnFadeSeconds: 1,
  bySeason: {
    for (final MapEntry(key: season, value: hours) in _hours.entries)
      season: SeasonLight(
        sunriseMinute: hours.sunrise,
        sunsetMinute: hours.sunset,
        night: _night,
        dawn: _dawn,
        day: _day,
        dusk: _dusk,
      ),
  },
);

LightSample _of(LightPoint point) => LightSample.of(point);

LightSample _mix(LightPoint from, LightPoint to, double t) =>
    LightSample.lerp(_of(from), _of(to), t);

void main() {
  final light = DayLight(_rules);

  for (final MapEntry(key: season, value: hours) in _hours.entries) {
    final rise = hours.sunrise.toDouble();
    final set = hours.sunset.toDouble();

    group('$season (sunrise ${hours.sunrise}, sunset ${hours.sunset})', () {
      test('night before the dawn and after the dusk', () {
        for (final minute in [
          0.0,
          rise - 31,
          rise - 30.01,
          set + 30,
          1439.99,
        ]) {
          expect(
            light.phaseAt(minute, season),
            LightPhase.night,
            reason: '$minute',
          );
          expect(
            light.sampleAt(minute, season),
            _of(_night),
            reason: '$minute',
          );
        }
      });

      test('the dawn goes from the night to its middle at the hour of '
          'sunrise, and from there to the day (RF-10, RF-13)', () {
        expect(light.phaseAt(rise - 30, season), LightPhase.dawn);
        expect(light.sampleAt(rise - 30, season), _of(_night));
        expect(light.sampleAt(rise - 15, season), _mix(_night, _dawn, 0.5));
        expect(light.phaseAt(rise, season), LightPhase.dawn);
        expect(light.sampleAt(rise, season), _of(_dawn));
        expect(light.sampleAt(rise + 6, season), _mix(_dawn, _day, 0.2));
        expect(light.phaseAt(rise + 29.99, season), LightPhase.dawn);
      });

      test('day from the end of the dawn to the start of the dusk', () {
        for (final minute in [rise + 30, (rise + set) / 2, set - 30.01]) {
          expect(
            light.phaseAt(minute, season),
            LightPhase.day,
            reason: '$minute',
          );
          expect(light.sampleAt(minute, season), _of(_day), reason: '$minute');
        }
      });

      test('the dusk goes from the day to its middle at the hour of '
          'sunset, and from there to the night (RF-10, RF-13)', () {
        expect(light.phaseAt(set - 30, season), LightPhase.dusk);
        expect(light.sampleAt(set - 30, season), _of(_day));
        expect(light.sampleAt(set - 10, season), _mix(_day, _dusk, 2 / 3));
        expect(light.phaseAt(set, season), LightPhase.dusk);
        expect(light.sampleAt(set, season), _of(_dusk));
        expect(light.sampleAt(set + 15, season), _mix(_dusk, _night, 0.5));
        expect(light.phaseAt(set + 29.99, season), LightPhase.dusk);
      });
    });
  }

  test('the middle of a transition mixes each component on its own', () {
    // Spring, 15 minutes into the dawn: half from the night to the dawn.
    final sample = light.sampleAt(7 * 60 + 15, Season.spring);
    expect(sample.r, closeTo((0x20 + 0xFF) / 2, 1e-9));
    expect(sample.g, closeTo((0x40 + 0x80) / 2, 1e-9));
    expect(sample.b, closeTo((0x80 + 0x00) / 2, 1e-9));
    expect(sample.intensity, closeTo((0.5 + 0.9) / 2, 1e-9));
  });

  test('the light is the one of the season asked for', () {
    // 07:00 is night in winter (dawn from 08:00) and dawn in spring.
    expect(light.phaseAt(7 * 60, Season.winter), LightPhase.night);
    expect(light.phaseAt(7 * 60, Season.spring), LightPhase.dawn);
  });

  test('a transition of another length moves the borders', () {
    final longer = DayLight(
      LightRules(
        transitionMinutes: 120,
        seasonFadeMinutes: 0,
        returnFadeSeconds: 0,
        bySeason: _rules.bySeason,
      ),
    );
    expect(longer.phaseAt(6 * 60 + 30, Season.spring), LightPhase.dawn);
    expect(longer.sampleAt(6 * 60 + 30, Season.spring), _of(_night));
    expect(longer.phaseAt(8 * 60 + 29, Season.spring), LightPhase.dawn);
    expect(longer.phaseAt(8 * 60 + 30, Season.spring), LightPhase.day);
  });
}
