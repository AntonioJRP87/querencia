import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/guard.dart';

import '../../support/fake_app_logger.dart';

void main() {
  late FakeAppLogger logger;

  setUp(() => logger = FakeAppLogger());

  group('guard', () {
    test('returns Right with the value and logs nothing', () async {
      final result = await guard(() async => 42, logger: logger);

      expect(result, right<Failure, int>(42));
      expect(logger.calls, isEmpty);
    });

    test('returns Right with an empty result', () async {
      final result = await guard<List<int>>(() async => [], logger: logger);

      expect(result.isRight(), isTrue);
      expect(result.getRight().toNullable(), isEmpty);
      expect(logger.calls, isEmpty);
    });

    test('turns an exception into Left(UnexpectedFailure)', () async {
      final error = StateError('boom');

      final result = await guard<int>(() async => throw error, logger: logger);

      final failure = result.getLeft().toNullable();
      expect(failure, isA<UnexpectedFailure>());
      expect(failure!.cause, error);
      expect(failure.message, contains('boom'));
    });

    test('logs the error once with its cause and stack trace', () async {
      final error = StateError('boom');

      await guard<int>(() async => throw error, logger: logger);

      expect(logger.errors, hasLength(1));
      expect(logger.errors.single.error, error);
      expect(logger.errors.single.stackTrace, isNotNull);
    });

    test('catches errors thrown synchronously by the body', () async {
      final result = await guard<int>(
        () => throw StateError('sync'),
        logger: logger,
      );

      expect(result.isLeft(), isTrue);
      expect(logger.errors, hasLength(1));
    });

    test('uses onError to choose the failure type', () async {
      final result = await guard<int>(
        () async => throw StateError('disk'),
        logger: logger,
        onError: (error, stackTrace) => StorageFailure('disk', cause: error),
      );

      expect(result.getLeft().toNullable(), isA<StorageFailure>());
      expect(logger.errors, hasLength(1));
    });
  });
}
