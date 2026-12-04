import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/action_candidate.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/footprint.dart';
import 'package:querencia/features/controls/domain/entities/target_state.dart';
import 'package:querencia/features/controls/domain/usecases/find_action_target.dart';
import 'package:querencia/features/map/domain/entities/invalid_position_failure.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

void main() {
  const rules = ActionRules(
    reachTiles: 1.5,
    animalReachTiles: 2,
    coneDegrees: 90,
    switchMarginTiles: 0.25,
    tieTiles: 0.05,
    minSwitchMilliseconds: 150,
    footprintRadiusTiles: 0.5,
    facingMinTilt: 0.1,
    holeDp: 96,
    buttonDp: 88,
    pressMilliseconds: 80,
    blinkMilliseconds: 150,
    contourDp: 2,
    idleOpacity: 0.5,
    useAction: ActionLabel(id: 'use', textKey: 'actionUse'),
    actions: [],
  );
  final useCase = FindActionTarget(rules);
  const player = MapPoint(x: 10, y: 10);
  const east = MapPoint(x: 1, y: 0);
  final fresh = TargetState.initial(const Duration(milliseconds: 150));

  const house = ActionCandidate(
    id: '7',
    definition: ActionDefinition(
      objectName: 'casa',
      id: 'enter',
      textKey: 'actionEnter',
      reach: ActionReach.object,
    ),
    footprint: Footprint.circle(centre: MapPoint(x: 11, y: 10), radius: 0),
    depth: 0,
  );

  FindActionTargetParams params({
    MapPoint at = player,
    MapPoint facing = east,
    List<ActionCandidate> candidates = const [house],
    TargetState? state,
    Duration elapsed = const Duration(milliseconds: 16),
  }) => FindActionTargetParams(
    player: at,
    facing: facing,
    candidates: candidates,
    state: state ?? fresh,
    elapsed: elapsed,
  );

  test('success: gives the object in front and the new state', () async {
    final result = (await useCase(params())).getOrElse((_) => throw Error());
    expect(result.target?.id, '7');
    expect(result.state.currentId, '7');
    expect(result.state.sinceChange, Duration.zero);
  });

  test('empty: no candidates means no target', () async {
    final result = (await useCase(
      params(candidates: const []),
    )).getOrElse((_) => throw Error());
    expect(result.target, isNull);
    expect(result.state.currentId, isNull);
  });

  test('the state comes back and the frame time is added to it', () async {
    const state = TargetState(
      currentId: '7',
      sinceChange: Duration(milliseconds: 20),
    );
    final result = (await useCase(
      params(state: state),
    )).getOrElse((_) => throw Error());
    expect(result.state.currentId, '7');
    expect(result.state.sinceChange, const Duration(milliseconds: 36));
  });

  test(
    'the same answer as the finder: one result for button and contour',
    () async {
      final a = await useCase(params());
      final b = await useCase(params());
      expect(a, b);
    },
  );

  group('error: a point that is not a number', () {
    for (final (name, p) in [
      ('player NaN', params(at: const MapPoint(x: double.nan, y: 1))),
      (
        'player infinite',
        params(at: const MapPoint(x: 1, y: double.infinity)),
      ),
      (
        'facing NaN',
        params(facing: const MapPoint(x: double.nan, y: 0)),
      ),
      (
        'facing infinite',
        params(facing: const MapPoint(x: double.negativeInfinity, y: 0)),
      ),
    ]) {
      test(name, () async {
        final result = await useCase(p);
        expect(
          result.match((f) => f, (_) => null),
          isA<InvalidPositionFailure>(),
        );
      });
    }
  });
}
