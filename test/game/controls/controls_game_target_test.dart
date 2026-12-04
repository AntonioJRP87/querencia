import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/features/controls/domain/entities/action_candidate.dart';
import 'package:querencia/features/controls/domain/entities/footprint.dart';
import 'package:querencia/features/controls/domain/entities/target_state.dart';
import 'package:querencia/features/controls/domain/usecases/find_action_target.dart';
import 'package:querencia/features/map/domain/entities/invalid_position_failure.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/game/controls/controls_game.dart';

import '../../support/controls_game_harness.dart';
import '../../support/fake_app_logger.dart';

class _MockFindActionTarget extends Mock implements FindActionTarget {}

void main() {
  late ControlsGameHarness h;
  late FakeAppLogger logger;

  const texts = {
    'actionUse': 'Usar',
    'actionEnter': 'Entrar',
    'actionPickUp': 'Recoger',
    'actionPet': 'Acariciar',
  };

  setUpAll(() async => h = await ControlsGameHarness.load());
  setUp(() => logger = FakeAppLogger());

  Future<ControlsGame> pump(WidgetTester tester) =>
      h.pump(tester, logger: logger, actionTexts: texts);

  MapObject objectNamed(ControlsGame game, String name) =>
      game.objectComponents.firstWhere((c) => c.object.name == name).object;

  Footprint footprintOf(MapObject o) => o.footprint == null
      ? Footprint.circle(centre: o.base, radius: 0.5)
      : Footprint.polygon(points: o.footprint!.points);

  /// Puts the player [distance] tiles from the footprint of [object], on the
  /// side of [from], looking at it.
  void standBefore(
    ControlsGame game,
    MapObject object, {
    required MapPoint from,
    double distance = 1,
  }) {
    final footprint = footprintOf(object);
    final near = footprint.nearestPoint(from)!;
    final dx = from.x - near.x;
    final dy = from.y - near.y;
    final length = math.sqrt(dx * dx + dy * dy);
    game.player.base = MapPoint(
      x: near.x + dx / length * distance,
      y: near.y + dy / length * distance,
    );
    game.facing.arrivedAt(base: game.player.base, footprint: footprint);
  }

  /// The point of the map that is [tiles] from [object] (far from the others).
  MapPoint farSideOf(MapObject object) =>
      MapPoint(x: object.base.x - 3, y: object.base.y - 3);

  group('a house', () {
    testWidgets('close and in front: "Entrar" and its contour', (
      tester,
    ) async {
      final game = await pump(tester);
      final house = objectNamed(game, 'casa');
      standBefore(game, house, from: farSideOf(house));

      await h.advance(tester, game, 20);

      expect(game.action.button.text, 'Entrar');
      expect(game.action.button.actionId, 'enter');
      expect(game.action.button.opacity, 1);
      expect(game.action.target?.id, '${house.id}');
      expect(
        game.action.contour.target,
        same(
          game.objectComponents.firstWhere((c) => c.object.id == house.id),
        ),
      );
    });

    testWidgets('pressing it logs the action and the object', (tester) async {
      final game = await pump(tester);
      final house = objectNamed(game, 'casa');
      standBefore(game, house, from: farSideOf(house));
      await h.advance(tester, game, 20);

      game.pointerDown(1, Vector2(720, 304));
      await h.advance(tester, game, 100);
      game.pointerUp(1);

      expect(
        logger.debugs.map((c) => c.message),
        ['action=enter target=${house.id}'],
      );
      expect(game.action.contour.isBlinking, isTrue);
    });

    testWidgets('not in front (looking away): "Usar" and no contour', (
      tester,
    ) async {
      final game = await pump(tester);
      final house = objectNamed(game, 'casa');
      standBefore(game, house, from: farSideOf(house));
      // Looks the other way round.
      game.facing.moved(
        from: game.player.base,
        to: MapPoint(
          x: game.player.base.x + (game.player.base.x - house.base.x),
          y: game.player.base.y + (game.player.base.y - house.base.y),
        ),
      );

      await h.advance(tester, game, 20);

      expect(game.action.button.text, 'Usar');
      expect(game.action.contour.target, isNull);
    });
  });

  testWidgets('a mushroom: "Recoger" and its contour', (tester) async {
    final game = await pump(tester);
    final mushroom = objectNamed(game, 'seta');
    standBefore(game, mushroom, from: farSideOf(mushroom));

    await h.advance(tester, game, 20);

    expect(game.action.button.text, 'Recoger');
    expect(game.action.target?.id, '${mushroom.id}');
    expect(game.action.contour.target, isNotNull);
  });

  testWidgets('next to a tree: "Usar" and no contour', (tester) async {
    final game = await pump(tester);
    final others = [
      objectNamed(game, 'casa'),
      objectNamed(game, 'seta'),
    ];
    // A tree that is far from every object that has an action.
    final tree = game.objectComponents
        .map((c) => c.object)
        .where((o) => o.name == 'arbol')
        .firstWhere(
          (o) => others.every(
            (other) =>
                math.sqrt(
                  math.pow(o.base.x - other.base.x, 2) +
                      math.pow(o.base.y - other.base.y, 2),
                ) >
                6,
          ),
        );
    standBefore(game, tree, from: farSideOf(tree));

    await h.advance(tester, game, 20);

    expect(game.action.button.text, 'Usar');
    expect(game.action.button.opacity, 0.5);
    expect(game.action.target, isNull);
    expect(game.action.contour.target, isNull);
  });

  group('the dog', () {
    testWidgets('in front and near: "Acariciar", contour on the dog, and the '
        'action is logged', (tester) async {
      final game = await pump(tester);
      final start = game.player.base;
      final f = game.facing.facing;
      game.dog.base = MapPoint(x: start.x + f.x * 2.2, y: start.y + f.y * 2.2);

      await h.advance(tester, game, 20);

      expect(game.action.button.text, 'Acariciar');
      expect(game.action.target?.id, ControlsGame.dogCandidateId);
      expect(game.action.contour.target, same(game.dog));

      game.pointerDown(1, Vector2(720, 304));
      await h.advance(tester, game, 100);
      game.pointerUp(1);
      expect(
        logger.debugs.map((c) => c.message),
        ['action=pet target=dog'],
      );
    });

    testWidgets('the contour follows the dog when it moves', (tester) async {
      final game = await pump(tester);
      final start = game.player.base;
      final f = game.facing.facing;
      game.dog.base = MapPoint(x: start.x + f.x * 2.2, y: start.y + f.y * 2.2);
      await h.advance(tester, game, 20);
      expect(game.action.contour.target, same(game.dog));

      game.dog.base = MapPoint(x: start.x + f.x * 2.4, y: start.y + f.y * 2.4);
      await h.advance(tester, game, 10);

      expect(game.action.contour.position, game.dog.position);
    });
  });

  group('no blinking', () {
    testWidgets('a target that is lost is kept until 150 ms have gone by', (
      tester,
    ) async {
      final game = await pump(tester);
      final house = objectNamed(game, 'casa');
      standBefore(game, house, from: farSideOf(house));
      await h.advance(tester, game, 20);
      expect(game.action.target, isNotNull);

      game.player.base = const MapPoint(x: 2, y: 2);
      await h.advance(tester, game, 100);
      expect(game.action.target, isNotNull);

      await h.advance(tester, game, 100);
      expect(game.action.target, isNull);
      expect(game.action.button.text, 'Usar');
    });

    testWidgets('button and contour always agree, frame by frame', (
      tester,
    ) async {
      final game = await pump(tester);
      final house = objectNamed(game, 'casa');
      standBefore(game, house, from: farSideOf(house));
      var changes = 0;
      String? last;
      await h.advance(
        tester,
        game,
        600,
        onStep: () {
          expect(
            game.action.button.hasTarget,
            game.action.contour.target != null,
          );
          final now = game.action.target?.id;
          if (now != last) changes++;
          last = now;
        },
      );
      expect(changes, 1);
    });
  });

  group('the search of the target', () {
    testWidgets('a failure is logged and the game goes on', (tester) async {
      final find = _MockFindActionTarget();
      registerFallbackValue(
        const FindActionTargetParams(
          player: MapPoint.zero,
          facing: MapPoint(x: 0, y: 1),
          candidates: <ActionCandidate>[],
          state: TargetState(sinceChange: Duration.zero),
          elapsed: Duration.zero,
        ),
      );
      when(() => find(any())).thenAnswer(
        (_) async => left(const InvalidPositionFailure(MapPoint.zero)),
      );
      final game = await h.pump(tester, logger: logger, findActionTarget: find);

      await h.advance(tester, game, 50);

      expect(logger.errors, isNotEmpty);
      expect(game.action.target, isNull);
      expect(game.action.button.text, 'actionUse');
    });

    testWidgets('only one search at a time: the time is added to the next', (
      tester,
    ) async {
      final game = await pump(tester);
      final house = objectNamed(game, 'casa');
      standBefore(game, house, from: farSideOf(house));
      // Many frames in one go, without letting the search answer in between.
      for (var i = 0; i < 5; i++) {
        game.update(0.01);
      }
      await tester.runAsync(game.settled);
      expect(game.action.target, isNotNull);
    });
  });

  group('a new game', () {
    testWidgets('starts with no target, "Usar" and no contour', (
      tester,
    ) async {
      final first = await pump(tester);
      final house = objectNamed(first, 'casa');
      standBefore(first, house, from: farSideOf(house));
      await h.advance(tester, first, 20);
      expect(first.action.target, isNotNull);

      final second = await pump(tester);
      expect(second.action.target, isNull);
      expect(second.action.contour.target, isNull);
      expect(second.action.button.text, 'Usar');
      expect(second.action.button.opacity, 0.5);
    });
  });
}
