import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/di/injection_container.dart';
import 'package:querencia/core/errors/app_logger.dart';

class _Service {
  _Service() {
    created++;
  }

  static int created = 0;
}

class _CounterBloc extends Bloc<int, int> {
  _CounterBloc() : super(0);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => _Service.created = 0);
  tearDown(resetDependencies);

  group('configureDependencies', () {
    test('registers the app config of the given flavor', () async {
      await configureDependencies(const AppConfig(Flavor.dev));

      expect(getIt<AppConfig>(), const AppConfig(Flavor.dev));
      expect(getIt<AppConfig>().isDev, isTrue);
    });

    test('registers one logger shared by everyone', () async {
      await configureDependencies(const AppConfig(Flavor.prod));

      expect(getIt<AppLogger>(), isA<DeveloperLogger>());
      expect(getIt<AppLogger>(), same(getIt<AppLogger>()));
    });

    test('runs the extra registrations with the container', () async {
      var received = <GetIt>[];

      await configureDependencies(
        const AppConfig(Flavor.dev),
        extra: [
          (container) => received = [container],
        ],
      );

      expect(received, [getIt]);
    });
  });

  group('registrations', () {
    test('a lazy singleton is created on first use and then reused', () async {
      await configureDependencies(
        const AppConfig(Flavor.dev),
        extra: [(c) => c.registerLazySingleton<_Service>(_Service.new)],
      );
      expect(_Service.created, 0);

      final first = getIt<_Service>();
      final second = getIt<_Service>();

      expect(first, same(second));
      expect(_Service.created, 1);
    });

    test('a Bloc registered as a factory is new on every request', () async {
      await configureDependencies(
        const AppConfig(Flavor.dev),
        extra: [(c) => c.registerFactory<_CounterBloc>(_CounterBloc.new)],
      );

      final first = getIt<_CounterBloc>();
      final second = getIt<_CounterBloc>();

      expect(first, isNot(same(second)));
      await first.close();
      await second.close();
    });
  });

  group('resetDependencies', () {
    test('leaves the container empty', () async {
      await configureDependencies(
        const AppConfig(Flavor.dev),
        extra: [(c) => c.registerLazySingleton<_Service>(_Service.new)],
      );

      await resetDependencies();

      expect(getIt.isRegistered<AppConfig>(), isFalse);
      expect(getIt.isRegistered<AppLogger>(), isFalse);
      expect(getIt.isRegistered<_Service>(), isFalse);
    });

    test('allows configuring again with another flavor', () async {
      await configureDependencies(const AppConfig(Flavor.dev));
      await resetDependencies();

      await configureDependencies(const AppConfig(Flavor.prod));

      expect(getIt<AppConfig>().isDev, isFalse);
    });

    test('does nothing on an empty container', () async {
      await resetDependencies();

      expect(getIt.isRegistered<AppConfig>(), isFalse);
    });
  });
}
