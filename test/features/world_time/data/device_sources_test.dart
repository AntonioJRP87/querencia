import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/data/datasources/device_region_source.dart';
import 'package:querencia/features/world_time/data/datasources/secure_seed_source.dart';

void main() {
  group('DeviceRegionSource (RF-6, RNF-6)', () {
    String? regionOf(Locale locale) =>
        DeviceRegionSource(locale: () => locale).regionCode();

    test('gives the country of the locale of the device in capitals', () {
      expect(regionOf(const Locale('es', 'AR')), 'AR');
      expect(regionOf(const Locale('en', 'nz')), 'NZ');
    });

    test('gives null without a country', () {
      expect(regionOf(const Locale('es')), isNull);
      expect(regionOf(const Locale('es', '')), isNull);
    });

    test('reads the locale every time it is asked (RF-7)', () {
      var locale = const Locale('es', 'ES');
      final source = DeviceRegionSource(locale: () => locale);
      expect(source.regionCode(), 'ES');
      locale = const Locale('pt', 'BR');
      expect(source.regionCode(), 'BR');
    });

    test('by default reads the locale of the platform', () {
      expect(() => DeviceRegionSource().regionCode(), returnsNormally);
    });
  });

  group('SecureSeedSource (RF-19)', () {
    test('gives an integer of 32 bits', () {
      final source = SecureSeedSource(random: Random(1));
      for (var i = 0; i < 1000; i++) {
        expect(source.nextSeed(), inInclusiveRange(0, 0xFFFFFFFF));
      }
    });

    test('can give numbers above 31 bits', () {
      final source = SecureSeedSource(random: Random(2));
      final seeds = [for (var i = 0; i < 200; i++) source.nextSeed()];
      expect(seeds.any((seed) => seed > 0x7FFFFFFF), isTrue);
    });

    test('by default uses a secure random', () {
      expect(
        SecureSeedSource().nextSeed(),
        inInclusiveRange(0, 0xFFFFFFFF),
      );
    });
  });
}
