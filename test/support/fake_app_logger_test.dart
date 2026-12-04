import 'package:flutter_test/flutter_test.dart';

import 'fake_app_logger.dart';

void main() {
  test('FakeAppLogger keeps what it receives at the debug level', () {
    final logger = FakeAppLogger()
      ..debug('action=enter target=7')
      ..info('hello');

    expect(logger.calls.map((c) => c.level), ['debug', 'info']);
    expect(logger.debugs.single.message, 'action=enter target=7');
    expect(logger.errors, isEmpty);
  });
}
