import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';
import 'package:querencia/features/world_time/presentation/world_time_inputs_loader.dart';
import 'package:querencia/game/world_time/world_time_inputs.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/fake_game_clock.dart';
import '../domain/usecases/world_time_test_rules.dart';

class _MockLoadWorldTimeSetup extends Mock implements LoadWorldTimeSetup {}

class _MockGetDisplayedWeatherDays extends Mock
    implements GetDisplayedWeatherDays {}

void main() {
  late _MockLoadWorldTimeSetup load;
  late _MockGetDisplayedWeatherDays getDays;
  late FakeGameClock clock;
  late FakeAppLogger logger;
  late WorldTimeInputsLoader loader;

  final setup = WorldTimeSetup(
    rules: testWorldTimeRules,
    hemisphere: const HemisphereInfo(
      preference: null,
      effective: Hemisphere.north,
      regionCode: null,
    ),
    gameSave: GameSave(seed: 1, createdAt: DateTime(2027, 4, 2)),
    today: WeatherDay(
      date: const LocalDate(2027, 7, 10),
      season: Season.summer,
      morning: Weather.sunny,
    ),
    previous: null,
  );

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    load = _MockLoadWorldTimeSetup();
    getDays = _MockGetDisplayedWeatherDays();
    clock = FakeGameClock();
    logger = FakeAppLogger();
    loader = WorldTimeInputsLoader(
      loadSetup: load,
      clock: clock,
      getDisplayedWeatherDays: getDays,
      logger: logger,
    );
  });

  test('gives the setup with the clock of the game, the weather days and '
      'the logger (RF-39)', () async {
    when(() => load(any())).thenAnswer((_) async => right(setup));
    final inputs = await loader();
    expect(
      inputs,
      WorldTimeInputs(
        setup: setup,
        clock: clock,
        getDisplayedWeatherDays: getDays,
        logger: logger,
      ),
    );
  });

  test('if the setup cannot be had, there is no world time and it is '
      'logged; the map still opens (RF-43)', () async {
    when(
      () => load(any()),
    ).thenAnswer((_) async => left(const StorageFailure('broken')));
    expect(await loader(), isNull);
    expect(logger.errors.single.message, contains('broken'));
  });
}
