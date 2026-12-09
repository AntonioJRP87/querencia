import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/services/animation_selector.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';

import '../../../support/animal_files_check.dart';
import '../../../support/controls_files_check.dart';

void main() {
  late AnimalCatalog catalog;
  late ControlsRules controls;
  late AnimationSelector selector;
  late AnimalArt dog;
  late AnimalArt hen;

  setUp(() async {
    catalog = await readAnimalCatalog();
    controls = await readControlsRules();
    selector = AnimationSelector(catalog.rules);
    dog = catalog.byId('dog')!;
    hen = catalog.byId('hen')!;
  });

  AnimationChoice dogAt(double speed) =>
      selector.pick(art: dog, controls: controls, tilesPerSecond: speed);

  AnimationChoice henAt(double speed) =>
      selector.pick(art: hen, controls: controls, tilesPerSecond: speed);

  group('the dog (walks at 1.6 and runs at 4 tiles/s)', () {
    test('rests below 0.1 tiles/s', () {
      expect(dogAt(0).name, 'idle');
      expect(dogAt(0.099).name, 'idle');
    });

    test('walks from 0.1 tiles/s up to the middle of walk and run', () {
      // The middle of 1.6 and 4 is 2.8.
      expect(dogAt(0.1).name, 'walk');
      expect(dogAt(1.6).name, 'walk');
      expect(dogAt(2.8).name, 'walk');
    });

    test('runs above the middle', () {
      expect(dogAt(2.81).name, 'run');
      expect(dogAt(4).name, 'run');
      expect(dogAt(9).name, 'run');
    });

    test('the middle follows the speeds of the controls', () {
      final faster = controls.copyWith(dogTilesPerSecond: 6);
      final choice = selector.pick(
        art: dog,
        controls: faster,
        tilesPerSecond: 3.5,
      );
      // The middle of 1.6 and 6 is 3.8.
      expect(choice.name, 'walk');
    });

    test('plays at the real speed over the nominal one of its animation', () {
      expect(dogAt(1.6).playback, closeTo(1, 1e-9));
      expect(dogAt(1.76).playback, closeTo(1.1, 1e-9));
      expect(dogAt(4).playback, closeTo(1, 1e-9));
      expect(dogAt(3.6).playback, closeTo(0.9, 1e-9));
    });

    test('the playback is held between 0.8 and 1.2', () {
      expect(dogAt(0.5).playback, 0.8); // walking at 0.5: would be 0.31
      expect(dogAt(2.8).playback, 1.2); // walking at 2.8: would be 1.75
      expect(dogAt(2.9).playback, 0.8); // running at 2.9: would be 0.725
      expect(dogAt(9).playback, 1.2);
    });

    test('resting plays at normal speed', () {
      expect(dogAt(0).playback, 1);
      expect(dogAt(0.05).playback, 1);
    });
  });

  group('the hen (no run: it walks whenever it moves)', () {
    test('rests below 0.1 and walks from there, however fast', () {
      expect(henAt(0.09).name, 'idle');
      expect(henAt(0.1).name, 'walk');
      expect(henAt(0.29).name, 'walk');
      expect(henAt(5).name, 'walk');
    });

    test('plays the same way: the real speed over its nominal one', () {
      expect(henAt(0.29).playback, closeTo(1, 1e-9));
      expect(henAt(0.29 * 1.1).playback, closeTo(1.1, 1e-9));
      expect(henAt(0.1).playback, 0.8);
      expect(henAt(5).playback, 1.2);
    });
  });

  group('what is not a speed', () {
    test('a speed that is not a number or is negative is rest', () {
      for (final bad in [double.nan, double.infinity, -1.0]) {
        final choice = dogAt(bad);
        expect(choice.name, 'idle', reason: '$bad');
        expect(choice.playback, 1);
      }
    });

    test('an animal with a walk that has no speed plays at normal speed', () {
      const still = AnimalArt(
        id: 'statue',
        model: 'statue',
        heightTiles: 1,
        animations: {
          'idle': NominalSpeed.fixed(0),
          'walk': NominalSpeed.fixed(0),
        },
      );
      final choice = selector.pick(
        art: still,
        controls: controls,
        tilesPerSecond: 1,
      );
      expect(choice.name, 'walk');
      expect(choice.playback, 1);
    });

    test('an animal with no idle or walk is a programming error', () {
      const broken = AnimalArt(
        id: 'broken',
        model: 'broken',
        heightTiles: 1,
        animations: {'eat': NominalSpeed.fixed(0)},
      );
      expect(
        () => selector.pick(art: broken, controls: controls, tilesPerSecond: 1),
        throwsStateError,
      );
    });
  });
}
