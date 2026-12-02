import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/errors/failure.dart';

void main() {
  group('Failure', () {
    test('keeps its message and cause', () {
      final cause = StateError('boom');
      final failure = StorageFailure('cannot open', cause: cause);

      expect(failure.message, 'cannot open');
      expect(failure.cause, cause);
    });

    test('has no cause by default', () {
      expect(const UnexpectedFailure('x').cause, isNull);
    });

    test('compares by type, message and cause', () {
      expect(const StorageFailure('a'), const StorageFailure('a'));
      expect(const StorageFailure('a'), isNot(const StorageFailure('b')));
      expect(
        const StorageFailure('a'),
        isNot(const MigrationFailure('a')),
      );
    });

    test('every subtype is a Failure', () {
      expect(const StorageFailure('a'), isA<Failure>());
      expect(const MigrationFailure('a'), isA<Failure>());
      expect(const UnexpectedFailure('a'), isA<Failure>());
    });
  });
}
