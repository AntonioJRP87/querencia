import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/world_scene/domain/services/animal_depth.dart';
import 'package:querencia/game/map/depth_priority.dart';

void main() {
  test('the height step of the domain is the one of the drawing priority', () {
    final random = math.Random(1);
    for (var i = 0; i < 500; i++) {
      final base = MapPoint(
        x: random.nextDouble() * 50 - 5,
        y: random.nextDouble() * 50 - 5,
      );
      expect(
        depthPriority(base: base, order: 0) ~/ 65536,
        AnimalDepth.heightStep(base),
        reason: '$base',
      );
    }
  });

  test(
    'the rank of a tie, as the order of the priority, puts them in line',
    () {
      final entries = [
        const DepthEntry(id: 'left', base: MapPoint(x: 2, y: 8)),
        const DepthEntry(id: 'right', base: MapPoint(x: 7, y: 3)),
        const DepthEntry(id: 'low', base: MapPoint(x: 9, y: 9)),
      ];
      final ranks = const AnimalDepth().tieRanks(entries);
      int priority(DepthEntry e) =>
          depthPriority(base: e.base, order: 100 + ranks[e.id]!);

      expect(priority(entries[0]), lessThan(priority(entries[1])));
      expect(priority(entries[1]), lessThan(priority(entries[2])));
    },
  );
}
