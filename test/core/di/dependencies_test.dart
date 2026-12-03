import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/database/database_opener.dart';
import 'package:querencia/core/di/injection_container.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/system_game_clock.dart';
import 'package:querencia/core/time/ticker.dart';
import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/design_data/domain/repositories/design_data_repository.dart';
import 'package:querencia/features/design_data/domain/usecases/validate_design_data.dart';
import 'package:querencia/features/home_test/presentation/bloc/home_test_bloc.dart';
import 'package:querencia/features/session/data/repositories/session_repository_impl.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';
import 'package:querencia/features/session/domain/usecases/get_session_snapshot.dart';
import 'package:querencia/features/session/domain/usecases/has_saved_game.dart';
import 'package:querencia/features/session/domain/usecases/open_session.dart';
import 'package:querencia/features/session/domain/usecases/save_last_played.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';
import 'package:querencia/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/domain/repositories/settings_repository.dart';
import 'package:querencia/features/settings/domain/usecases/get_language.dart';
import 'package:querencia/features/settings/domain/usecases/save_language.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

/// Checks the registrations of the real app: what is a singleton, what is a
/// factory and that the pieces work together on a real (temporary) database.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('querencia_di_'));

  tearDown(() async {
    getIt.allowReassignment = false;
    await resetDependencies();
    if (folder.existsSync()) folder.deleteSync(recursive: true);
  });

  /// The app registrations, with the database in a temporary folder because
  /// the platform folder is not available in tests.
  Future<void> configure() => configureDependencies(
    const AppConfig(Flavor.dev),
    extra: [
      (GetIt container) {
        // Replace the opener of the app with one on a temporary folder.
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

  Future<void> configureAndOpen() async {
    await configure();
    final opened = await getIt<DatabaseOpener>().open();
    expect(opened.isRight(), isTrue);
    addTearDown(() => getIt<DatabaseOpener>().database.close());
  }

  group('time', () {
    test(
      'the game clock and the ticker are the real ones, one for all',
      () async {
        await configure();

        expect(getIt<GameClock>(), isA<SystemGameClock>());
        expect(getIt<GameClock>(), same(getIt<GameClock>()));
        expect(getIt<Ticker>(), isA<SystemTicker>());
        expect(getIt<Ticker>(), same(getIt<Ticker>()));
      },
    );

    test('the time rules are loaded before configuring ends', () async {
      await configure();

      expect(
        getIt<TimeRules>(),
        const TimeRules(
          stepMinutes: 15,
          maxCatchUpDays: 60,
          autosaveSeconds: 30,
        ),
      );
    });
  });

  group('the database', () {
    test('is not touched until the opener opens it', () async {
      await configure();

      expect(getIt.isRegistered<AppDatabase>(), isTrue);
      expect(getIt.get<AppDatabase>, throwsStateError);
    });

    test('is the one the opener opened, once open', () async {
      await configureAndOpen();

      expect(getIt<AppDatabase>(), same(getIt<DatabaseOpener>().database));
    });

    test('there is one opener for the whole app', () async {
      await configure();

      expect(getIt<DatabaseOpener>(), same(getIt<DatabaseOpener>()));
    });
  });

  group('repositories and use cases are lazy singletons', () {
    test('the repositories', () async {
      await configureAndOpen();

      expect(getIt<SessionRepository>(), isA<SessionRepositoryImpl>());
      expect(getIt<SessionRepository>(), same(getIt<SessionRepository>()));
      expect(getIt<SettingsRepository>(), isA<SettingsRepositoryImpl>());
      expect(getIt<SettingsRepository>(), same(getIt<SettingsRepository>()));
    });

    test('the use cases', () async {
      await configureAndOpen();

      expect(getIt<OpenSession>(), same(getIt<OpenSession>()));
      expect(getIt<SaveLastPlayed>(), same(getIt<SaveLastPlayed>()));
      expect(getIt<HasSavedGame>(), same(getIt<HasSavedGame>()));
      expect(getIt<GetSessionSnapshot>(), same(getIt<GetSessionSnapshot>()));
      expect(getIt<GetLanguage>(), same(getIt<GetLanguage>()));
      expect(getIt<SaveLanguage>(), same(getIt<SaveLanguage>()));
    });

    test('they are not created until someone asks for them', () async {
      await configure();

      // The database is still closed: building a repository now would fail,
      // and nothing did.
      expect(getIt.isRegistered<SessionRepository>(), isTrue);
      expect(getIt.get<SessionRepository>, throwsStateError);
    });

    test('the router is one for the whole app', () async {
      await configure();

      expect(getIt<GoRouter>(), same(getIt<GoRouter>()));
    });
  });

  group('design data', () {
    test('the repository and the validation are lazy singletons', () async {
      await configure();

      expect(
        getIt<DesignDataRepository>(),
        same(getIt<DesignDataRepository>()),
      );
      expect(getIt<ValidateDesignData>(), same(getIt<ValidateDesignData>()));
    });

    test('they need no database, so they work before it is open', () async {
      await configure();

      final result = await getIt<ValidateDesignData>()(const NoParams());

      expect(result.isRight(), isTrue, reason: '${result.getLeft()}');
    });
  });

  group('the blocs are factories', () {
    test('StartupBloc is new on every request', () async {
      await configure();

      final first = getIt<StartupBloc>();
      final second = getIt<StartupBloc>();

      expect(first, isNot(same(second)));
      await first.close();
      await second.close();
    });

    test('AutosaveBloc is new on every request', () async {
      await configure();

      final first = getIt<AutosaveBloc>();
      final second = getIt<AutosaveBloc>();

      expect(first, isNot(same(second)));
      await first.close();
      await second.close();
    });

    test('HomeTestBloc is new on every request', () async {
      await configure();

      final first = getIt<HomeTestBloc>();
      final second = getIt<HomeTestBloc>();

      expect(first, isNot(same(second)));
      await first.close();
      await second.close();
    });

    test('LocaleBloc is new on every request', () async {
      await configure();

      final first = getIt<LocaleBloc>();
      final second = getIt<LocaleBloc>();

      expect(first, isNot(same(second)));
      await first.close();
      await second.close();
    });
  });

  group('what is created before the database is open', () {
    test('the router and the blocs can be created at once', () async {
      await configure();

      final router = getIt<GoRouter>();
      final locale = getIt<LocaleBloc>();
      final autosave = getIt<AutosaveBloc>();

      expect(router, isNotNull);
      expect(locale.state.choice, isNull);
      expect(autosave.state, const AutosaveState());
      await locale.close();
      await autosave.close();
    });

    test('and they work once the database is open', () async {
      await configure();
      final locale = getIt<LocaleBloc>();
      await getIt<DatabaseOpener>().open();
      addTearDown(() => getIt<DatabaseOpener>().database.close());

      locale.add(const LocaleChanged(AppLanguage.en));
      await locale.stream.firstWhere((s) => s.choice == AppLanguage.en);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final saved = await getIt<GetLanguage>()(const NoParams());
      expect(saved.getRight().toNullable(), AppLanguage.en);
      await locale.close();
    });
  });

  group('everything together on a real database', () {
    test('the first start has nothing to catch up with', () async {
      await configure();
      final startup = getIt<StartupBloc>()..add(const StartupRequested());

      final state = await startup.stream.firstWhere(
        (s) => s is! StartupInProgress,
      );

      expect(state, const StartupReady(CatchUp.none));
      await startup.close();
      await getIt<DatabaseOpener>().database.close();
    });

    test('the second start remembers when the game was last played', () async {
      await configure();
      final first = getIt<StartupBloc>()..add(const StartupRequested());
      await first.stream.firstWhere((s) => s is! StartupInProgress);
      await first.close();
      await getIt<DatabaseOpener>().database.close();

      // A new run of the app on the same folder.
      await resetDependencies();
      await configure();
      final second = getIt<StartupBloc>()..add(const StartupRequested());
      final state = await second.stream.firstWhere(
        (s) => s is! StartupInProgress,
      );

      expect(state, isA<StartupReady>());
      final catchUp = (state as StartupReady).catchUp;
      expect(catchUp.previousLastPlayedAt, isNotNull);
      expect(catchUp.clockWentBack, isFalse);
      await second.close();
      await getIt<DatabaseOpener>().database.close();
    });

    test('the language choice survives a restart', () async {
      await configureAndOpen();
      await getIt<SaveLanguage>()(AppLanguage.en);
      await getIt<DatabaseOpener>().database.close();

      await resetDependencies();
      await configure();
      await getIt<DatabaseOpener>().open();
      final choice = await getIt<GetLanguage>()(const NoParams());

      expect(choice.getRight().toNullable(), AppLanguage.en);
      await getIt<DatabaseOpener>().database.close();
    });
  });
}
