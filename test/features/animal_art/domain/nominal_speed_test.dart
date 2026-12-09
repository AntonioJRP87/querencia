import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';

import '../../../support/controls_files_check.dart';

void main() {
  late ControlsRules controls;

  setUp(() async => controls = await readControlsRules());

  test('a speed of its own does not depend on the controls', () {
    expect(const NominalSpeed.fixed(0.29).resolve(controls), 0.29);
    expect(const NominalSpeed.fixed(0.29).controlsRule, isNull);
  });

  test('a speed that follows the controls gives the value of the rule', () {
    expect(
      const NominalSpeed.fromControls('walkTilesPerSecond').resolve(controls),
      controls.walkTilesPerSecond,
    );
    expect(
      const NominalSpeed.fromControls('runTilesPerSecond').resolve(controls),
      controls.runTilesPerSecond,
    );
    expect(
      const NominalSpeed.fromControls('dogTilesPerSecond').resolve(controls),
      controls.dogTilesPerSecond,
    );
  });

  test('the dog of the data walks like the player and runs like the dog', () {
    // The numbers of the game (GDD section 6, 9 Dec 2026), read from the file.
    expect(controls.walkTilesPerSecond, 1.6);
    expect(controls.dogTilesPerSecond, 4);
  });

  test('a rule that does not exist is a programming error', () {
    expect(
      () => const NominalSpeed.fromControls(
        'flyTilesPerSecond',
      ).resolve(controls),
      throwsStateError,
    );
  });

  test('two speeds with the same value are equal', () {
    expect(const NominalSpeed.fixed(1), const NominalSpeed.fixed(1));
    expect(
      const NominalSpeed.fromControls('walkTilesPerSecond'),
      isNot(const NominalSpeed.fixed(1.6)),
    );
  });
}
