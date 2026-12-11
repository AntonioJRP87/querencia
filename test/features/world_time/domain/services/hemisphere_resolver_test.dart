import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/services/hemisphere_resolver.dart';

void main() {
  const resolver = HemisphereResolver();
  const south = {'AR', 'AU', 'BR', 'CL', 'NZ', 'PE', 'ZA'};

  Hemisphere resolve(HemispherePreference preference, String? region) =>
      resolver.resolve(
        preference: preference,
        regionCode: region,
        southCountries: south,
      );

  group('fixed preference', () {
    test('north is north whatever the region', () {
      expect(resolve(HemispherePreference.north, 'AR'), Hemisphere.north);
      expect(resolve(HemispherePreference.north, null), Hemisphere.north);
    });

    test('south is south whatever the region', () {
      expect(resolve(HemispherePreference.south, 'ES'), Hemisphere.south);
      expect(resolve(HemispherePreference.south, null), Hemisphere.south);
    });
  });

  group('automatic', () {
    test('a region on the list of the south is south', () {
      expect(resolve(HemispherePreference.automatic, 'AR'), Hemisphere.south);
      expect(resolve(HemispherePreference.automatic, 'BR'), Hemisphere.south);
      expect(resolve(HemispherePreference.automatic, 'PE'), Hemisphere.south);
    });

    test('a region of the north is north', () {
      expect(resolve(HemispherePreference.automatic, 'ES'), Hemisphere.north);
      expect(resolve(HemispherePreference.automatic, 'US'), Hemisphere.north);
    });

    test('an equatorial region that is not on the list is north', () {
      expect(resolve(HemispherePreference.automatic, 'EC'), Hemisphere.north);
      expect(resolve(HemispherePreference.automatic, 'KE'), Hemisphere.north);
      expect(resolve(HemispherePreference.automatic, 'ID'), Hemisphere.north);
    });

    test('the region is compared without case or spaces', () {
      expect(resolve(HemispherePreference.automatic, 'ar'), Hemisphere.south);
      expect(resolve(HemispherePreference.automatic, ' nz '), Hemisphere.south);
    });

    test('without region it is north', () {
      expect(resolve(HemispherePreference.automatic, null), Hemisphere.north);
      expect(resolve(HemispherePreference.automatic, ''), Hemisphere.north);
      expect(resolve(HemispherePreference.automatic, '  '), Hemisphere.north);
    });

    test('with an empty list of the south everything is north', () {
      expect(
        resolver.resolve(
          preference: HemispherePreference.automatic,
          regionCode: 'AR',
          southCountries: const {},
        ),
        Hemisphere.north,
      );
    });
  });
}
