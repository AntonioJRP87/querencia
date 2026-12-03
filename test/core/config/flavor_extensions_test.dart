import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/config/flavor_extensions.dart';

void main() {
  test('by default adds nothing: no routes, wrapper, controls or steps', () {
    const extensions = FlavorExtensions();

    expect(extensions.routes, isEmpty);
    expect(extensions.aboveRouter, isNull);
    expect(extensions.homeTestControls, isNull);
    expect(extensions.afterDatabaseOpen, isEmpty);
  });
}
