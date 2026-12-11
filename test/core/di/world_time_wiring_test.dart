import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/database/database_opener.dart';
import 'package:querencia/core/di/injection_container.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/repositories/device_sources.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';
import 'package:querencia/features/world_time/domain/usecases/ensure_game_save.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/get_weather_day.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_rules.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';
import 'package:querencia/features/world_time/domain/usecases/save_hemisphere_preference.dart';

/// The world time (spec 009) in the container of the real app, in both
/// flavors, on a real (temporary) database.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('querencia_wt_'));

  tearDown(() async {
    getIt.allowReassignment = false;
    await resetDependencies();
    if (folder.existsSync()) folder.deleteSync(recursive: true);
  });

  Future<void> configure(Flavor flavor) => configureDependencies(
    AppConfig(flavor),
    extra: [
      (GetIt container) {
        container
          ..allowReassignment = true
          ..registerLazySingleton<DatabaseOpener>(
            () => DatabaseOpener(
              directory: () async => folder,
              logger: container<AppLogger>(),
            ),
          );
      },
    ],
  );

  Future<void> start() async {
    final startup = getIt<StartupBloc>()..add(const StartupRequested());
    final state = await startup.stream.firstWhere(
      (s) => s is! StartupInProgress,
    );
    expect(state, isA<StartupReady>());
    await startup.close();
  }

  Future<GameSave> storedGameSave() async =>
      (await getIt<WorldTimeRepository>().getGameSave())
          .getRight()
          .toNullable()!;

  for (final flavor in Flavor.values) {
    group('$flavor', () {
      test('resolves every registration of the world time, one for '
          'all', () async {
        await configure(flavor);
        // The rules are ready before the database is open.
        expect(getIt<WorldTimeRules>().weather.changeFromMinute, 600);

        await getIt<DatabaseOpener>().open();
        addTearDown(() => getIt<DatabaseOpener>().database.close());

        final singletons = <Object Function()>[
          getIt.get<WorldTimeRules>,
          getIt.get<WorldTimeRepository>,
          getIt.get<RegionSource>,
          getIt.get<SeedSource>,
          getIt.get<LoadWorldTimeRules>,
          getIt.get<EnsureGameSave>,
          getIt.get<GetHemisphere>,
          getIt.get<SaveHemispherePreference>,
          getIt.get<GetWeatherDay>,
          getIt.get<GetDisplayedWeatherDays>,
          getIt.get<LoadWorldTimeSetup>,
        ];
        for (final resolve in singletons) {
          expect(resolve(), same(resolve()));
        }
      });

      test('the first start creates the game save and the second does not '
          'change it (RF-19)', () async {
        await configure(flavor);
        await start();
        final first = await storedGameSave();
        await getIt<DatabaseOpener>().database.close();

        // A new run of the app on the same folder.
        await resetDependencies();
        await configure(flavor);
        await start();
        final second = await storedGameSave();
        await getIt<DatabaseOpener>().database.close();

        expect(second, first);
        expect(first.seed, inInclusiveRange(0, 0xFFFFFFFF));
      });

      test('after the start, the setup of a map has the weather of the '
          'hour seen', () async {
        await configure(flavor);
        await start();
        addTearDown(() => getIt<DatabaseOpener>().database.close());

        final setup = (await getIt<LoadWorldTimeSetup>()(
          const NoParams(),
        )).getRight().toNullable()!;
        expect(setup.gameSave, await storedGameSave());
        final stored = await getIt<WorldTimeRepository>().getWeatherDay(
          setup.today.date,
        );
        expect(stored.getRight().toNullable(), setup.today);
      });
    });
  }
}
