import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/features/map/domain/usecases/move_on_map.dart';
import 'package:querencia/game/map/components/map_object_component.dart';
import 'package:querencia/game/map/depth_priority.dart';
import 'package:querencia/game/map/map_game.dart';

import '../../support/map_world_fixture.dart';

/// A move that finishes only when the test says so, to see the order of calls.
class _ManualMove implements MoveOnMap {
  final List<MoveParams> calls = [];
  final List<Completer<Either<Failure, MapPoint>>> _pending = [];

  int get inFlight => _pending.where((c) => !c.isCompleted).length;

  @override
  Future<Either<Failure, MapPoint>> call(MoveParams params) {
    calls.add(params);
    final completer = Completer<Either<Failure, MapPoint>>();
    _pending.add(completer);
    return completer.future;
  }

  /// Finishes the oldest unfinished move, with the object at [at].
  void finishNext(MapPoint at) =>
      _pending.firstWhere((c) => !c.isCompleted).complete(right(at));
}

void main() {
  late MapWorldFixture fixture;

  setUpAll(() async {
    fixture = await MapWorldFixture.load();
  });

  Future<MapGame> pumpGame(WidgetTester tester, {MoveOnMap? move}) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final game = MapGame(
      map: fixture.world,
      bundle: fixture.bundle,
      moveOnMap: move ?? const MoveOnMap(),
    );
    await tester.runAsync(() async {
      await tester.pumpWidget(GameWidget(game: game));
      await game.toBeLoaded();
    });
    await tester.pump();
    return game;
  }

  IsometricProjection projection() => IsometricProjection.forMap(
    rules: fixture.rules,
    heightInTiles: fixture.world.heightInTiles,
  );

  bool blocked(MapPoint at) => const CollisionResolver().overlaps(
    at,
    fixture.rules.testObjectRadius,
    fixture.world.collisions,
  );

  MapObjectComponent named(MapGame game, String name) =>
      game.objectComponents.firstWhere((c) => c.object.name == name);

  group('the test object', () {
    testWidgets('starts at the start point of the map', (tester) async {
      final game = await pumpGame(tester);

      expect(game.testObject.base, fixture.world.start);
      final screen = projection().toScreen(fixture.world.start!);
      expect(game.testObject.position.x, closeTo(screen.x, 1e-9));
      expect(game.testObject.position.y, closeTo(screen.y, 1e-9));
      expect(game.testObject.anchor, Anchor.bottomCenter);
    });

    testWidgets('is a capsule of 1.5 tiles high with a base of half a tile', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      expect(game.testObject.size.y, 1.5 * fixture.rules.tileHeight);
      expect(
        game.testObject.size.x,
        fixture.rules.testObjectBaseTiles * fixture.rules.tileWidth / 2,
      );
    });

    testWidgets('is in the world, in front of the ground', (tester) async {
      final game = await pumpGame(tester);

      expect(game.world.children, contains(game.testObject));
      expect(game.testObject.priority, greaterThan(groundPriority));
    });

    testWidgets('moves where it is dragged when the way is free', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      await game.dragTestObjectTo(const MapPoint(x: 3, y: 1));
      await tester.pump();

      expect(game.testObject.base.x, closeTo(3, 1e-6));
      expect(game.testObject.base.y, closeTo(1, 1e-6));
      final screen = projection().toScreen(game.testObject.base);
      expect(game.testObject.position.x, closeTo(screen.x, 1e-9));
      expect(game.testObject.position.y, closeTo(screen.y, 1e-9));
    });

    testWidgets('does not go through the house', (tester) async {
      final game = await pumpGame(tester);
      await game.dragTestObjectTo(const MapPoint(x: 3, y: 5));

      await game.dragTestObjectTo(const MapPoint(x: 9, y: 5));

      expect(blocked(game.testObject.base), isFalse);
      expect(game.testObject.base.x, lessThan(4));
    });

    testWidgets('slides along the free side of what blocks it', (tester) async {
      final game = await pumpGame(tester);
      await game.dragTestObjectTo(const MapPoint(x: 3, y: 5));

      // Into the wall of the house and down along it: only the way down is
      // free, and the target is inside the house.
      await game.dragTestObjectTo(const MapPoint(x: 5, y: 5.8));

      expect(blocked(game.testObject.base), isFalse);
      expect(game.testObject.base.x, lessThan(3.8));
      expect(game.testObject.base.y, closeTo(5.8, 0.05));
    });

    testWidgets('does not leave the map', (tester) async {
      final game = await pumpGame(tester);
      final radius = fixture.rules.testObjectRadius;

      await game.dragTestObjectTo(const MapPoint(x: -5, y: -5));
      expect(game.testObject.base.x, greaterThanOrEqualTo(radius - 1e-6));
      expect(game.testObject.base.y, greaterThanOrEqualTo(radius - 1e-6));

      await game.dragTestObjectTo(const MapPoint(x: 30, y: 1));
      expect(game.testObject.base.x, lessThanOrEqualTo(12 - radius + 1e-6));
    });

    testWidgets('stays in place if the move fails', (tester) async {
      final game = await pumpGame(tester);
      final before = game.testObject.base;

      await game.dragTestObjectTo(const MapPoint(x: double.nan, y: 1));

      expect(game.testObject.base, before);
    });

    testWidgets('is behind the house from the back and in front from the '
        'front', (tester) async {
      final game = await pumpGame(tester);
      final house = named(game, 'casa');

      await game.dragTestObjectTo(const MapPoint(x: 3, y: 5));
      expect(game.testObject.priority, lessThan(house.priority));

      await game.dragTestObjectTo(const MapPoint(x: 3, y: 8));
      await game.dragTestObjectTo(const MapPoint(x: 7.5, y: 7.5));
      expect(game.testObject.priority, greaterThan(house.priority));

      await game.dragTestObjectTo(const MapPoint(x: 3, y: 5));
      expect(game.testObject.priority, lessThan(house.priority));
    });

    testWidgets('its priority follows the depth of its base', (tester) async {
      final game = await pumpGame(tester);

      await game.dragTestObjectTo(const MapPoint(x: 3, y: 3));

      expect(
        game.testObject.priority,
        depthPriority(
          base: game.testObject.base,
          order: fixture.world.objects.length,
        ),
      );
    });

    testWidgets('is behind the tree when it goes up the tree', (tester) async {
      final game = await pumpGame(tester);
      final tree = named(game, 'arbol');

      await game.dragTestObjectTo(const MapPoint(x: 8, y: 1.5));
      expect(game.testObject.priority, lessThan(tree.priority));

      await game.dragTestObjectTo(const MapPoint(x: 10, y: 5));
      expect(game.testObject.priority, greaterThan(tree.priority));
    });

    testWidgets('follows a finger that drags over the canvas', (tester) async {
      final game = await pumpGame(tester);
      final from = game.camera.localToGlobal(
        Vector2(
          projection().toScreen(game.testObject.base).x,
          projection().toScreen(game.testObject.base).y,
        ),
      );
      final goal = projection().toScreen(const MapPoint(x: 3, y: 1));
      final to = game.camera.localToGlobal(Vector2(goal.x, goal.y));

      final gesture = await tester.startGesture(Offset(from.x, from.y));
      await gesture.moveTo(Offset(to.x, to.y));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(game.testObject.base.x, closeTo(3, 0.05));
      expect(game.testObject.base.y, closeTo(1, 0.05));
    });
  });

  group('two drags in a row', () {
    testWidgets('never overlap: the second waits for the first', (
      tester,
    ) async {
      final move = _ManualMove();
      final game = await pumpGame(tester, move: move);

      unawaited(game.dragTestObjectTo(const MapPoint(x: 2, y: 1)));
      unawaited(game.dragTestObjectTo(const MapPoint(x: 3, y: 1)));
      final last = game.dragTestObjectTo(const MapPoint(x: 4, y: 1));

      expect(move.calls, hasLength(1));
      expect(move.inFlight, 1);

      move.finishNext(const MapPoint(x: 2, y: 1));
      await tester.pump();
      expect(move.calls, hasLength(2));
      expect(move.inFlight, 1);

      move.finishNext(const MapPoint(x: 4, y: 1));
      await last;
      expect(move.inFlight, 0);
    });

    testWidgets('only the last target counts, from where the object is', (
      tester,
    ) async {
      final move = _ManualMove();
      final game = await pumpGame(tester, move: move);

      unawaited(game.dragTestObjectTo(const MapPoint(x: 2, y: 1)));
      unawaited(game.dragTestObjectTo(const MapPoint(x: 3, y: 1)));
      final last = game.dragTestObjectTo(const MapPoint(x: 4, y: 1));
      move.finishNext(const MapPoint(x: 1.5, y: 1));
      await tester.pump();
      move.finishNext(const MapPoint(x: 4, y: 1));
      await last;

      expect(move.calls.map((c) => c.to), [
        const MapPoint(x: 2, y: 1),
        const MapPoint(x: 4, y: 1),
      ]);
      expect(move.calls[1].from, const MapPoint(x: 1.5, y: 1));
      expect(game.testObject.base, const MapPoint(x: 4, y: 1));
    });

    testWidgets('a new drag after finishing starts a new move', (tester) async {
      final move = _ManualMove();
      final game = await pumpGame(tester, move: move);

      final first = game.dragTestObjectTo(const MapPoint(x: 2, y: 1));
      move.finishNext(const MapPoint(x: 2, y: 1));
      await first;
      unawaited(game.dragTestObjectTo(const MapPoint(x: 3, y: 1)));

      expect(move.calls, hasLength(2));
      expect(move.calls.last.from, const MapPoint(x: 2, y: 1));
    });
  });
}
