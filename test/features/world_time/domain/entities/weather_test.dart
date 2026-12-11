import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';

void main() {
  test('only rain and storm count as rain', () {
    final rainy = Weather.values.where((weather) => weather.isRain).toSet();
    expect(rainy, {Weather.rain, Weather.storm});
  });

  test('there are six kinds of weather and four light phases', () {
    expect(Weather.values, hasLength(6));
    expect(LightPhase.values, hasLength(4));
  });
}
