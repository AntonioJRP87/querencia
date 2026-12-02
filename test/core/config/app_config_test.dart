import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';

void main() {
  group('AppConfig', () {
    test('is dev only for the dev flavor', () {
      expect(const AppConfig(Flavor.dev).isDev, isTrue);
      expect(const AppConfig(Flavor.prod).isDev, isFalse);
    });

    test('keeps its flavor', () {
      expect(const AppConfig(Flavor.prod).flavor, Flavor.prod);
    });

    test('compares by flavor', () {
      expect(const AppConfig(Flavor.dev), const AppConfig(Flavor.dev));
      expect(
        const AppConfig(Flavor.dev),
        isNot(const AppConfig(Flavor.prod)),
      );
    });
  });

  group('Flavor', () {
    test('has exactly dev and prod', () {
      expect(Flavor.values, [Flavor.dev, Flavor.prod]);
    });
  });
}
