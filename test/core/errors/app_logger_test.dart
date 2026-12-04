import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/errors/app_logger.dart';

void main() {
  group('DeveloperLogger', () {
    test('is an AppLogger', () {
      expect(DeveloperLogger(), isA<AppLogger>());
    });

    test('logs info and errors without throwing', () {
      final logger = DeveloperLogger();

      expect(() => logger.info('hello'), returnsNormally);
      expect(() => logger.debug('details'), returnsNormally);
      expect(() => logger.error('failed'), returnsNormally);
      expect(
        () => logger.error(
          'failed',
          error: StateError('boom'),
          stackTrace: StackTrace.current,
        ),
        returnsNormally,
      );
    });
  });
}
