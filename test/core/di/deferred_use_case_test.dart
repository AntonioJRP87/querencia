import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/di/deferred_use_case.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';

class _Double implements UseCase<int, int> {
  int calls = 0;

  @override
  Future<Either<Failure, int>> call(int params) async {
    calls++;
    return right(params * 2);
  }
}

void main() {
  test('does not look the use case up until it is called', () {
    var lookups = 0;
    DeferredUseCase<int, int>(() {
      lookups++;
      return _Double();
    });

    expect(lookups, 0);
  });

  test('forwards the parameters and returns the result', () async {
    final inner = _Double();
    final deferred = DeferredUseCase<int, int>(() => inner);

    expect(await deferred(21), right<Failure, int>(42));
    expect(inner.calls, 1);
  });

  test('looks the use case up at every call, so it can change', () async {
    var current = _Double();
    final deferred = DeferredUseCase<int, int>(() => current);

    await deferred(1);
    final replacement = _Double();
    current = replacement;
    await deferred(1);

    expect(replacement.calls, 1);
  });

  test(
    'returns a failure instead of throwing if it is not available yet',
    () async {
      final deferred = DeferredUseCase<int, int>(
        () => throw StateError('The database is not open'),
      );

      final result = await deferred(1);

      expect(result.getLeft().toNullable(), isA<UnexpectedFailure>());
    },
  );

  test('returns the failure of the use case as it is', () async {
    const failure = StorageFailure('cannot read');
    const deferred = DeferredUseCase<int, int>(_failing);

    expect(await deferred(1), left<Failure, int>(failure));
  });
}

class _Failing implements UseCase<int, int> {
  @override
  Future<Either<Failure, int>> call(int params) async =>
      left(const StorageFailure('cannot read'));
}

UseCase<int, int> _failing() => _Failing();
