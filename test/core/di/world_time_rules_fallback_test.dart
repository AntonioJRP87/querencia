import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/di/register_world_time.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_rules.dart';

import '../../features/world_time/domain/usecases/world_time_test_rules.dart';
import '../../support/fake_app_logger.dart';

class _MockLoadWorldTimeRules extends Mock implements LoadWorldTimeRules {}

/// The rules of the world time never keep the app from starting (spec 009,
/// RF-43): whatever goes wrong while they load, the container is ready with
/// the rules by default and the error is in the log.
void main() {
  late GetIt container;
  late FakeAppLogger logger;
  late _MockLoadWorldTimeRules load;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    container = GetIt.asNewInstance();
    logger = FakeAppLogger();
    load = _MockLoadWorldTimeRules();
  });

  tearDown(() => container.reset());

  Future<WorldTimeRules> ready(LoadWorldTimeRules Function() useCase) async {
    container.registerSingletonAsync<WorldTimeRules>(
      () => loadWorldTimeRulesOrDefaults(useCase, logger),
    );
    await container.allReady(timeout: const Duration(seconds: 1));
    return container<WorldTimeRules>();
  }

  test('gives the rules that were loaded', () async {
    when(() => load(any())).thenAnswer((_) async => right(testWorldTimeRules));
    expect(await ready(() => load), testWorldTimeRules);
    expect(logger.errors, isEmpty);
  });

  test('if loading throws, the container is ready with the rules by '
      'default and the error is logged', () async {
    when(() => load(any())).thenThrow(StateError('boom'));
    expect(await ready(() => load), WorldTimeDefaults.rules);
    expect(logger.errors.single.error, isA<StateError>());
  });

  test('if the use case cannot even be made, the same', () async {
    expect(
      await ready(() => throw StateError('not registered')),
      WorldTimeDefaults.rules,
    );
    expect(logger.errors, hasLength(1));
  });

  test('if it gives a failure, the rules by default and the failure in '
      'the log', () async {
    when(
      () => load(any()),
    ).thenAnswer((_) async => left(const StorageFailure('broken')));
    expect(await ready(() => load), WorldTimeDefaults.rules);
    expect(logger.errors.single.message, contains('broken'));
  });
}
