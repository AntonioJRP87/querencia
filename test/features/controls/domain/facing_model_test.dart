import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/footprint.dart';
import 'package:querencia/features/controls/domain/services/facing_model.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

void main() {
  const projection = IsometricProjection.withOrigin(
    tileWidth: 128,
    tileHeight: 64,
    originX: 0,
  );
  const minTilt = 0.1;
  const origin = MapPoint(x: 10, y: 10);

  FacingModel model() =>
      FacingModel.facingDown(projection: projection, minTilt: minTilt);

  double length(MapPoint p) => math.sqrt(p.x * p.x + p.y * p.y);

  test('at the start it faces down on the screen', () {
    final facing = model().facing;
    final onScreen = projection.toScreen(
      MapPoint(x: origin.x + facing.x, y: origin.y + facing.y),
    );
    final base = projection.toScreen(origin);
    expect(onScreen.x - base.x, closeTo(0, 1e-9));
    expect(onScreen.y - base.y, greaterThan(0));
    expect(length(facing), closeTo(1, 1e-12));
  });

  test('a real displacement turns it, as a unit vector', () {
    final m = model()..moved(from: origin, to: const MapPoint(x: 10, y: 13));
    expect(m.facing.x, closeTo(0, 1e-12));
    expect(m.facing.y, closeTo(1, 1e-12));
  });

  test('a wall (no advance) keeps it', () {
    final m = model();
    final before = m.facing;
    m
      ..moved(from: origin, to: origin)
      ..moved(
        from: origin,
        to: const MapPoint(x: 10 + 1e-7, y: 10),
      );
    expect(m.facing, before);
  });

  test('a joystick tilt below 10 % keeps it; 10 % turns it', () {
    final m = model();
    final before = m.facing;
    m.moved(from: origin, to: const MapPoint(x: 11, y: 10), joystickTilt: 0.09);
    expect(m.facing, before);
    m.moved(from: origin, to: const MapPoint(x: 11, y: 10), joystickTilt: 0.1);
    expect(m.facing.x, closeTo(1, 1e-12));
  });

  test('a movement that is not the joystick has no tilt to look at', () {
    final m = model()..moved(from: origin, to: const MapPoint(x: 9, y: 10));
    expect(m.facing.x, closeTo(-1, 1e-12));
  });

  test('a cancelled route or one with no leg moves nothing: it is kept', () {
    final m = model()..moved(from: origin, to: const MapPoint(x: 12, y: 10));
    final last = m.facing;
    // No displacement is reported for it.
    m.moved(
      from: const MapPoint(x: 12, y: 10),
      to: const MapPoint(x: 12, y: 10),
    );
    expect(m.facing, last);
  });

  test('arriving at an object turns towards its footprint', () {
    final m = model();
    const footprint = Footprint.circle(
      centre: MapPoint(x: 10, y: 13),
      radius: 1,
    );
    m.arrivedAt(base: origin, footprint: footprint);
    // The nearest point is (10, 12): to the south in tiles.
    expect(m.facing.x, closeTo(0, 1e-12));
    expect(m.facing.y, closeTo(1, 1e-12));
  });

  test('arriving at a polygon turns towards its nearest point', () {
    final m = model();
    const footprint = Footprint.polygon(
      points: [
        MapPoint(x: 8, y: 7),
        MapPoint(x: 9, y: 7),
        MapPoint(x: 9, y: 8),
        MapPoint(x: 8, y: 8),
      ],
    );
    m.arrivedAt(base: origin, footprint: footprint);
    // Nearest corner (9, 8): direction (-1, -2).
    expect(m.facing.x, closeTo(-1 / math.sqrt(5), 1e-12));
    expect(m.facing.y, closeTo(-2 / math.sqrt(5), 1e-12));
  });

  test('arriving inside the footprint (distance 0) keeps it', () {
    final m = model()..moved(from: origin, to: const MapPoint(x: 12, y: 10));
    final last = m.facing;
    const footprint = Footprint.circle(centre: origin, radius: 1);
    m.arrivedAt(base: origin, footprint: footprint);
    expect(m.facing, last);
  });

  test('reset goes back to down on the screen', () {
    final initial = model().facing;
    final m = model()..moved(from: origin, to: const MapPoint(x: 12, y: 10));
    expect(m.facing, isNot(initial));
    m.reset();
    expect(m.facing, initial);
  });

  test('a point that is not a number changes nothing', () {
    final m = model();
    final before = m.facing;
    m
      ..moved(
        from: origin,
        to: const MapPoint(x: double.nan, y: 1),
      )
      ..arrivedAt(
        base: const MapPoint(x: double.infinity, y: 0),
        footprint: const Footprint.circle(centre: origin, radius: 1),
      );
    expect(m.facing, before);
  });
}
