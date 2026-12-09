import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/world_scene/domain/services/animal_depth.dart';

DepthEntry at(String id, double x, double y) => DepthEntry(
  id: id,
  base: MapPoint(x: x, y: y),
);

void main() {
  const depth = AnimalDepth();

  test('an animal alone is first of its height', () {
    expect(depth.tieRanks([at('a', 3, 4)]), {'a': 0});
    expect(depth.tieRanks(const []), isEmpty);
  });

  test('animals at different heights do not tie, whatever their x', () {
    final ranks = depth.tieRanks([at('a', 9, 1), at('b', 1, 9.5)]);
    expect(ranks, {'a': 0, 'b': 0});
  });

  test('on a tie of height, the one with more x goes in front', () {
    // x + y is 10 for both.
    final ranks = depth.tieRanks([at('left', 2, 8), at('right', 7, 3)]);
    expect(ranks['left'], 0);
    expect(ranks['right'], 1);
  });

  test('on a tie of height and x, the id decides', () {
    final ranks = depth.tieRanks([at('b', 5, 5), at('a', 5, 5), at('c', 5, 5)]);
    expect(ranks, {'a': 0, 'b': 1, 'c': 2});
  });

  test('the order does not depend on the order of the list', () {
    final entries = [
      at('a', 5, 5),
      at('b', 6, 4),
      at('c', 4, 6),
      at('d', 1, 1),
    ];
    final forward = depth.tieRanks(entries);
    final backward = depth.tieRanks(entries.reversed.toList());
    expect(backward, forward);
    expect(forward, {'a': 1, 'b': 2, 'c': 0, 'd': 0});
  });

  test('two heights that round to the same step are a tie', () {
    // The game gives 1000 steps to a tile: 0.0004 apart is the same step.
    final ranks = depth.tieRanks([at('a', 5, 5), at('b', 5.0004, 5)]);
    expect(ranks['a'], 0);
    expect(ranks['b'], 1);
  });

  test('the step is the one of the game', () {
    expect(AnimalDepth.stepsPerTile, 1000);
    expect(AnimalDepth.heightStep(const MapPoint(x: 1.2346, y: 2)), 3235);
  });

  test('a repeated id or a point that is not a number is an error', () {
    expect(
      () => depth.tieRanks([at('a', 1, 1), at('a', 2, 2)]),
      throwsArgumentError,
    );
    expect(() => depth.tieRanks([at('a', double.nan, 1)]), throwsArgumentError);
    expect(
      () => depth.tieRanks([at('a', 1, double.infinity)]),
      throwsArgumentError,
    );
  });
}
