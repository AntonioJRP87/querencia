import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';
import 'package:querencia/features/world_time/presentation/world_time_inputs_loader.dart';
import 'package:querencia/game/world_time/world_time_inputs.dart';

import 'fake_app_logger.dart';
import 'fake_game_clock.dart';

/// The bloc of the world time of the debug menu, for the tests of the
/// screens that show it or link with it (dev).
class MockWorldTimeDebugBloc
    extends MockBloc<WorldTimeDebugEvent, WorldTimeDebugState>
    implements WorldTimeDebugBloc {}

/// A loader of the world time for the tests of the screens.
class MockWorldTimeInputsLoader extends Mock implements WorldTimeInputsLoader {}

class _MockGetDisplayedWeatherDays extends Mock
    implements GetDisplayedWeatherDays {}

/// World time for the tests of the screens: the rules by default (nothing
/// is drawn), the north, a summer day and a clock at noon of that day.
WorldTimeInputs testWorldTimeInputs() => WorldTimeInputs(
  setup: WorldTimeSetup(
    rules: WorldTimeDefaults.rules,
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
  ),
  clock: FakeGameClock(DateTime(2027, 7, 10, 12)),
  getDisplayedWeatherDays: _MockGetDisplayedWeatherDays(),
  logger: FakeAppLogger(),
);
