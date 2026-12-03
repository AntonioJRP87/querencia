import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/session/domain/entities/dev_time_state.dart';
import 'package:querencia/features/session/domain/usecases/load_dev_time_state.dart';
import 'package:querencia/features/session/domain/usecases/save_dev_time_state.dart';

import '../../../../support/mock_session_repository.dart';

void main() {
  late MockSessionRepository repository;

  const state = DevTimeState(speed: 60, offset: Duration(days: 2));

  setUpAll(() => registerFallbackValue(DevTimeState.normal));

  setUp(() => repository = MockSessionRepository());

  group('LoadDevTimeState', () {
    test('returns the saved state', () async {
      when(
        () => repository.getDevTimeState(),
      ).thenAnswer((_) async => right(state));

      expect(
        await LoadDevTimeState(repository)(const NoParams()),
        right<Failure, DevTimeState>(state),
      );
    });

    test('returns normal time when nothing was saved', () async {
      when(
        () => repository.getDevTimeState(),
      ).thenAnswer((_) async => right(DevTimeState.normal));

      final loaded = await LoadDevTimeState(repository)(const NoParams());

      expect(loaded.getRight().toNullable(), DevTimeState.normal);
    });

    test('returns the failure of the repository', () async {
      when(() => repository.getDevTimeState()).thenAnswer(
        (_) async => left(const StorageFailure('cannot read')),
      );

      expect(
        await LoadDevTimeState(repository)(const NoParams()),
        left<Failure, DevTimeState>(const StorageFailure('cannot read')),
      );
    });
  });

  group('SaveDevTimeState', () {
    test('saves the state it is given', () async {
      when(
        () => repository.saveDevTimeState(any()),
      ).thenAnswer((_) async => right(unit));

      final result = await SaveDevTimeState(repository)(state);

      expect(result, right<Failure, Unit>(unit));
      verify(() => repository.saveDevTimeState(state)).called(1);
    });

    test('returns the failure of the repository', () async {
      when(() => repository.saveDevTimeState(any())).thenAnswer(
        (_) async => left(const StorageFailure('cannot save')),
      );

      expect(
        await SaveDevTimeState(repository)(state),
        left<Failure, Unit>(const StorageFailure('cannot save')),
      );
    });
  });
}
