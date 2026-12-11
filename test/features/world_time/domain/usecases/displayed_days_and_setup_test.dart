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
import 'package:querencia/features/world_time/domain/usecases/get_weather_day.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';

import '../../../../support/fake_app_logger.dart';
import '../../../../support/fake_game_clock.dart';
import '../../../../support/mock_world_time_repository.dart';
import 'world_time_test_rules.dart';

class _MockGetWeatherDay extends Mock implements GetWeatherDay {}

class _MockGetHemisphere extends Mock implements GetHemisphere {}

class _MockGetDisplayedWeatherDays extends Mock
    implements GetDisplayedWeatherDays {}

WeatherDay _day(LocalDate date) =>
    WeatherDay(date: date, season: Season.spring, morning: Weather.rain);

void main() {
  late MockWorldTimeRepository repository;
  late FakeAppLogger logger;
  final save = GameSave(seed: 3, createdAt: DateTime(2027, 4, 1, 9));
  const storage = StorageFailure('broken');

  setUpAll(() {
    registerFallbackValue(const LocalDate(2000, 1, 1));
    registerFallbackValue(const NoParams());
    registerFallbackValue(DateTime(2000));
  });

  setUp(() {
    repository = MockWorldTimeRepository();
    logger = FakeAppLogger();
    when(() => repository.getGameSave()).thenAnswer((_) async => right(save));
  });

  group('GetDisplayedWeatherDays (RF-28, RF-40, RF-41)', () {
    late _MockGetWeatherDay getWeatherDay;
    late FakeGameClock clock;
    late GetDisplayedWeatherDays displayed;

    setUp(() {
      getWeatherDay = _MockGetWeatherDay();
      clock = FakeGameClock(DateTime(2027, 5, 10, 12));
      displayed = GetDisplayedWeatherDays(
        getWeatherDay: getWeatherDay,
        repository: repository,
        rules: testWorldTimeRules,
        clock: clock,
        logger: logger,
      );
      when(() => getWeatherDay(any())).thenAnswer(
        (call) async => right(
          ResolvedWeatherDay(
            day: _day(call.positionalArguments.single as LocalDate),
            wasStored: false,
          ),
        ),
      );
    });

    Future<DisplayedWeatherDays> at(DateTime now) async {
      clock.set(now);
      return (await displayed(const NoParams())).getOrElse(
        (failure) => fail('$failure'),
      );
    }

    test('the hour seen is the one of the clock, the same one that '
        'GetWeatherDay uses', () async {
      clock.set(DateTime(2027, 6, 2, 12));
      final days = (await displayed(const NoParams())).getOrElse(
        (failure) => fail('$failure'),
      );
      expect(days.today.date, const LocalDate(2027, 6, 2));
    });

    test('gives the weather day of today and the one before', () async {
      final days = await at(DateTime(2027, 5, 10, 12));
      expect(days.today, _day(const LocalDate(2027, 5, 10)));
      expect(days.previous, _day(const LocalDate(2027, 5, 9)));
    });

    test('before 06:00 today is still the weather day of the day '
        'before', () async {
      final days = await at(DateTime(2027, 5, 10, 5, 30));
      expect(days.today.date, const LocalDate(2027, 5, 9));
      expect(days.previous!.date, const LocalDate(2027, 5, 8));
    });

    test('on the day of the creation there is no day before', () async {
      final days = await at(DateTime(2027, 4, 1, 15));
      expect(days.today.date, const LocalDate(2027, 4, 1));
      expect(days.previous, isNull);
      verify(() => getWeatherDay(any())).called(1);
    });

    test('a time before the creation shows the day of the creation and is '
        'logged (RF-41)', () async {
      final days = await at(DateTime(2027, 3, 1, 12));
      expect(days.today.date, const LocalDate(2027, 4, 1));
      expect(days.previous, isNull);
      expect(logger.calls, hasLength(1));
      expect(logger.calls.single.message, contains('2027-04-01'));
    });

    test('a clock that goes back shows the days of the hour seen '
        '(RF-40)', () async {
      final days = await at(DateTime(2027, 4, 20, 12));
      expect(days.today.date, const LocalDate(2027, 4, 20));
      expect(logger.calls, isEmpty);
    });

    test('without the day before, today is still given', () async {
      when(
        () => getWeatherDay(const LocalDate(2027, 5, 9)),
      ).thenAnswer((_) async => left(storage));
      final days = await at(DateTime(2027, 5, 10, 12));
      expect(days.today.date, const LocalDate(2027, 5, 10));
      expect(days.previous, isNull);
    });

    test('a failure with today is given back', () async {
      when(
        () => getWeatherDay(const LocalDate(2027, 5, 10)),
      ).thenAnswer((_) async => left(storage));
      expect(
        await displayed(const NoParams()),
        left<Failure, DisplayedWeatherDays>(storage),
      );
    });

    test('a failure with the game save is given back', () async {
      when(
        () => repository.getGameSave(),
      ).thenAnswer((_) async => left(storage));
      expect((await displayed(const NoParams())).isLeft(), isTrue);
    });
  });

  group('LoadWorldTimeSetup (RF-8, RF-39, RF-43): never fails', () {
    late _MockGetHemisphere getHemisphere;
    late _MockGetDisplayedWeatherDays displayed;
    late FakeGameClock clock;
    late LoadWorldTimeSetup load;
    const south = HemisphereInfo(
      preference: HemispherePreference.south,
      effective: Hemisphere.south,
      regionCode: 'ES',
    );

    setUp(() {
      getHemisphere = _MockGetHemisphere();
      displayed = _MockGetDisplayedWeatherDays();
      clock = FakeGameClock(DateTime(2027, 5, 10, 12));
      load = LoadWorldTimeSetup(
        rules: testWorldTimeRules,
        getHemisphere: getHemisphere,
        repository: repository,
        getDisplayedWeatherDays: displayed,
        clock: clock,
        logger: logger,
      );
      when(
        () => getHemisphere(any()),
      ).thenAnswer((_) async => right(south));
      when(() => displayed(any())).thenAnswer(
        (_) async => right(
          DisplayedWeatherDays(
            today: _day(const LocalDate(2027, 5, 10)),
            previous: _day(const LocalDate(2027, 5, 9)),
          ),
        ),
      );
    });

    Future<WorldTimeSetup> setup() async =>
        (await load(const NoParams())).getOrElse((failure) => fail('$failure'));

    test('gives the rules, the hemisphere, the game and the days of the '
        'hour seen', () async {
      final result = await setup();
      expect(result.rules, testWorldTimeRules);
      expect(result.hemisphere, south);
      expect(result.gameSave, save);
      expect(result.today, _day(const LocalDate(2027, 5, 10)));
      expect(result.previous, _day(const LocalDate(2027, 5, 9)));
      verify(() => displayed(const NoParams())).called(1);
      expect(logger.calls, isEmpty);
    });

    test('without the game save, a stand-in created now, logged', () async {
      when(
        () => repository.getGameSave(),
      ).thenAnswer((_) async => left(storage));
      final result = await setup();
      expect(result.gameSave.createdAt, DateTime(2027, 5, 10, 12));
      expect(logger.calls, isNotEmpty);
    });

    test('without the days, a sunny day of the season seen, logged '
        '(RF-43)', () async {
      when(() => displayed(any())).thenAnswer((_) async => left(storage));
      final result = await setup();
      // 10 May in the south is autumn.
      expect(
        result.today,
        WeatherDay(
          date: const LocalDate(2027, 5, 10),
          season: Season.autumn,
          morning: Weather.sunny,
        ),
      );
      expect(result.previous, isNull);
      expect(logger.calls, hasLength(1));
    });

    test('before 06:00 the stand-in day is the weather day before', () async {
      clock.set(DateTime(2027, 5, 10, 4));
      when(() => displayed(any())).thenAnswer((_) async => left(storage));
      expect((await setup()).today.date, const LocalDate(2027, 5, 9));
    });
  });
}
