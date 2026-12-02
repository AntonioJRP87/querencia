import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';

class _Double implements UseCase<int, int> {
  @override
  Future<Either<Failure, int>> call(int params) async => params < 0
      ? left(const UnexpectedFailure('negative'))
      : right(params * 2);
}

class _Ping implements UseCase<String, NoParams> {
  @override
  Future<Either<Failure, String>> call(NoParams params) async => right('pong');
}

void main() {
  group('UseCase', () {
    test('returns a Right on success', () async {
      expect(await _Double()(21), right<Failure, int>(42));
    });

    test('returns a Left instead of throwing on error', () async {
      expect(
        await _Double()(-1),
        left<Failure, int>(const UnexpectedFailure('negative')),
      );
    });

    test('NoParams lets a use case take no input', () async {
      expect(await _Ping()(const NoParams()), right<Failure, String>('pong'));
      expect(const NoParams(), const NoParams());
      expect(const NoParams().props, isEmpty);
    });
  });
}
