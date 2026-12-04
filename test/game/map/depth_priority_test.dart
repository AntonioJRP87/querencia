import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/game/map/depth_priority.dart';

void main() {
  const higher = MapPoint(x: 2, y: 2);
  const lower = MapPoint(x: 5, y: 4);

  group('depthPriority', () {
    test('what is lower on the screen has more priority', () {
      expect(
        depthPriority(base: lower, order: 0),
        greaterThan(depthPriority(base: higher, order: 0)),
      );
    });

    test('depends on x + y, not on x or y alone', () {
      expect(
        depthPriority(base: const MapPoint(x: 6, y: 1), order: 0),
        depthPriority(base: const MapPoint(x: 1, y: 6), order: 0),
      );
    });

    test('a very small step is told apart', () {
      expect(
        depthPriority(base: const MapPoint(x: 3.001, y: 3), order: 0),
        greaterThan(depthPriority(base: const MapPoint(x: 3, y: 3), order: 0)),
      );
    });

    test('a tie is always solved the same way: by the order', () {
      const base = MapPoint(x: 4, y: 4);

      final first = depthPriority(base: base, order: 0);
      final second = depthPriority(base: base, order: 1);

      expect(second, greaterThan(first));
      expect(depthPriority(base: base, order: 1), second);
    });

    test('the test object, with the last order, stays in front on a tie', () {
      const base = MapPoint(x: 4, y: 4);
      const objectsOfTheMap = 3;

      final testObject = depthPriority(base: base, order: objectsOfTheMap);

      for (var order = 0; order < objectsOfTheMap; order++) {
        expect(
          testObject,
          greaterThan(depthPriority(base: base, order: order)),
        );
      }
    });

    test('the order never beats the height', () {
      expect(
        depthPriority(base: const MapPoint(x: 1, y: 1.001), order: 0),
        greaterThan(
          depthPriority(base: const MapPoint(x: 1, y: 1), order: 65535),
        ),
      );
    });

    test('is above the ground even at the origin', () {
      expect(
        depthPriority(base: MapPoint.zero, order: 0),
        greaterThan(groundPriority),
      );
    });

    test('is a whole number that fits the biggest map of the game', () {
      final far = depthPriority(base: const MapPoint(x: 200, y: 200), order: 9);

      expect(far, greaterThan(0));
    });
  });

  group('the marker of a destination', () {
    test('is in front of the ground and behind every object', () {
      expect(markerPriority, greaterThan(groundPriority));

      // The lowest an object can be is at the top corner of the map.
      final lowest = depthPriority(base: MapPoint.zero, order: 0);
      expect(markerPriority, lessThan(lowest));
    });

    test('is behind an object whatever its base, at the top or not', () {
      for (final base in const [
        MapPoint.zero,
        MapPoint(x: 0.001, y: 0),
        MapPoint(x: 5, y: -3),
        MapPoint(x: 40, y: 30),
      ]) {
        expect(
          markerPriority,
          lessThan(depthPriority(base: base, order: 0)),
          reason: '$base',
        );
      }
    });
  });
}
