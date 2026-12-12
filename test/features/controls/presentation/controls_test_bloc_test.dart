import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/usecases/load_controls_setup.dart';
import 'package:querencia/features/controls/domain/usecases/validate_action_texts.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_bloc.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/test_action_rules.dart';
import '../../../support/world_time_inputs_fixture.dart';

class _MockLoadControlsSetup extends Mock implements LoadControlsSetup {}

class _MockValidateActionTexts extends Mock implements ValidateActionTexts {}

void main() {
  late _MockLoadControlsSetup loadSetup;
  late _MockValidateActionTexts validateTexts;
  late FakeAppLogger logger;

  const setup = ControlsSetup(
    map: WorldMap(
      fileName: 'mapa_grande.tmx',
      widthInTiles: 48,
      heightInTiles: 36,
      rules: MapRules(
        tileWidth: 128,
        tileHeight: 64,
        renderScale: 2,
        testObjectBaseTiles: 0.5,
        cameraMarginTiles: 2,
        cameraMarginVerticalTiles: 2,
      ),
      objects: [],
      collisions: [],
    ),
    controls: ControlsRules(
      joystickBaseDp: 112,
      joystickThumbDp: 48,
      joystickRestOpacity: 0.4,
      restZoneDp: 128,
      holdMilliseconds: 200,
      tapSlopDp: 8,
      runTiltThreshold: 0.5,
      walkTilesPerSecond: 1.6,
      runTilesPerSecond: 3.5,
      walkTiredTilesPerSecond: 0.96,
      pathCellTiles: 0.5,
      stuckSeconds: 0.5,
      dogMinTiles: 2,
      dogMaxTiles: 3,
      dogTilesPerSecond: 4,
      dogRepathSeconds: 0.5,
    ),
    camera: CameraRules(
      zoom: 1,
      settleSeconds: 0.3,
      centralZoneFraction: 0.5,
      snapDp: 0.5,
      followerWeight: 0.25,
    ),
    action: testActionRules,
  );
  const issues = [
    DesignDataIssue(
      file: 'mapa_grande.tmx',
      path: 'layer "limites"',
      reason: 'is required',
    ),
    DesignDataIssue(
      file: 'controls_rules.json',
      path: 'holdMilliseconds',
      reason: 'must be a positive integer',
    ),
  ];

  const textIssues = [
    DesignDataIssue(
      file: 'action_rules.json',
      path: 'useAction.textKey',
      reason: 'text "actionUse" is missing in "es"',
    ),
    DesignDataIssue(
      file: 'action_rules.json',
      path: 'actions[0].textKey',
      reason: 'text "actionEnter" has 20 characters (at most 14)',
    ),
  ];

  setUpAll(() {
    registerFallbackValue(const LoadControlsSetupParams(fileName: 'x'));
    registerFallbackValue(testActionRules);
  });

  setUp(() {
    loadSetup = _MockLoadControlsSetup();
    validateTexts = _MockValidateActionTexts();
    when(() => validateTexts(any())).thenAnswer((_) async => right(unit));
    logger = FakeAppLogger();
  });

  ControlsTestBloc build() => ControlsTestBloc(
    loadSetup: loadSetup,
    validateTexts: validateTexts,
    logger: logger,
  );

  void loads(Either<Failure, ControlsSetup> result) =>
      when(() => loadSetup(any())).thenAnswer((_) async => result);

  group('ControlsTestBloc', () {
    test('starts loading, with the joystick on the left', () {
      final bloc = build();

      expect(bloc.state, const ControlsTestState.loading());
    });

    blocTest<ControlsTestBloc, ControlsTestState>(
      'gives the game when the setup is valid',
      setUp: () => loads(right(setup)),
      build: build,
      act: (bloc) => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
      expect: () => [
        const ControlsTestState.ready(setup, JoystickSide.left),
      ],
      verify: (_) => verify(
        () => loadSetup(
          const LoadControlsSetupParams(fileName: 'mapa_grande.tmx'),
        ),
      ).called(1),
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'checks the texts of the action rules of the setup',
      setUp: () => loads(right(setup)),
      build: build,
      act: (bloc) => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
      verify: (_) => verify(() => validateTexts(testActionRules)).called(1),
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'fails with the issues of the texts, and logs each one',
      setUp: () {
        loads(right(setup));
        when(() => validateTexts(any())).thenAnswer(
          (_) async => left(const DesignDataFailure(textIssues)),
        );
      },
      build: build,
      act: (bloc) => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
      expect: () => [
        const ControlsTestState.failed(DesignDataFailure(textIssues)),
      ],
      verify: (_) {
        expect(logger.errors, hasLength(2));
        expect(logger.errors.first.message, contains('actionUse'));
      },
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'does not check the texts when the setup failed',
      setUp: () => loads(left(const DesignDataFailure(issues))),
      build: build,
      act: (bloc) => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
      verify: (_) => verifyNever(() => validateTexts(any())),
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'asks for the file that it is given',
      setUp: () => loads(right(setup)),
      build: build,
      act: (bloc) => bloc.add(const ControlsTestOpened('otro.tmx')),
      verify: (_) => verify(
        () => loadSetup(const LoadControlsSetupParams(fileName: 'otro.tmx')),
      ).called(1),
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'fails with the issues when the setup is not valid',
      setUp: () => loads(left(const DesignDataFailure(issues))),
      build: build,
      act: (bloc) => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
      expect: () => [
        const ControlsTestState.failed(DesignDataFailure(issues)),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'writes every issue to the log, not only the first',
      setUp: () => loads(left(const DesignDataFailure(issues))),
      build: build,
      act: (bloc) => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
      verify: (_) {
        expect(logger.errors, hasLength(2));
        expect(logger.errors[0].message, contains('layer "limites"'));
        expect(logger.errors[1].message, contains('holdMilliseconds'));
      },
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'fails with a failure that is not about data, and logs it once',
      setUp: () => loads(left(const StorageFailure('the disk'))),
      build: build,
      act: (bloc) => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
      expect: () => [
        const ControlsTestState.failed(StorageFailure('the disk')),
      ],
      verify: (_) {
        expect(logger.errors, hasLength(1));
        expect(logger.errors.single.message, 'the disk');
      },
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'loads again when it is opened a second time',
      setUp: () => loads(right(setup)),
      build: build,
      act: (bloc) async {
        bloc.add(const ControlsTestOpened('mapa_grande.tmx'));
        await bloc.stream.firstWhere((s) => s is ControlsTestReady);
        bloc.add(const ControlsTestOpened('mapa_grande.tmx'));
      },
      expect: () => [
        const ControlsTestState.ready(setup, JoystickSide.left),
        const ControlsTestState.loading(),
        const ControlsTestState.ready(setup, JoystickSide.left),
      ],
    );
  });

  group('the side of the joystick', () {
    blocTest<ControlsTestBloc, ControlsTestState>(
      'changed while the game is ready gives the game with the new side',
      setUp: () => loads(right(setup)),
      build: build,
      act: (bloc) async {
        bloc.add(const ControlsTestOpened('mapa_grande.tmx'));
        await bloc.stream.firstWhere((s) => s is ControlsTestReady);
        bloc.add(const JoystickSideChanged(JoystickSide.right));
      },
      expect: () => [
        const ControlsTestState.ready(setup, JoystickSide.left),
        const ControlsTestState.ready(setup, JoystickSide.right),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'changed to the side that it has says nothing',
      setUp: () => loads(right(setup)),
      build: build,
      act: (bloc) async {
        bloc.add(const ControlsTestOpened('mapa_grande.tmx'));
        await bloc.stream.firstWhere((s) => s is ControlsTestReady);
        bloc.add(const JoystickSideChanged(JoystickSide.left));
      },
      expect: () => [
        const ControlsTestState.ready(setup, JoystickSide.left),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'changed before the game is ready is the side of the game when it is',
      setUp: () => loads(right(setup)),
      build: build,
      act: (bloc) => bloc
        ..add(const JoystickSideChanged(JoystickSide.right))
        ..add(const ControlsTestOpened('mapa_grande.tmx')),
      expect: () => [
        const ControlsTestState.ready(setup, JoystickSide.right),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'is kept when the map is opened again',
      setUp: () => loads(right(setup)),
      build: build,
      act: (bloc) async {
        bloc.add(const ControlsTestOpened('mapa_grande.tmx'));
        await bloc.stream.firstWhere((s) => s is ControlsTestReady);
        bloc.add(const JoystickSideChanged(JoystickSide.right));
        await bloc.stream.firstWhere(
          (s) => s is ControlsTestReady && s.side == JoystickSide.right,
        );
        bloc.add(const ControlsTestOpened('mapa_grande.tmx'));
      },
      skip: 2,
      expect: () => [
        const ControlsTestState.loading(),
        const ControlsTestState.ready(setup, JoystickSide.right),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'changed while the map has failed does not hide the failure',
      setUp: () => loads(left(const DesignDataFailure(issues))),
      build: build,
      act: (bloc) async {
        bloc.add(const ControlsTestOpened('mapa_grande.tmx'));
        await bloc.stream.firstWhere((s) => s is ControlsTestFailed);
        bloc.add(const JoystickSideChanged(JoystickSide.right));
      },
      expect: () => [
        const ControlsTestState.failed(DesignDataFailure(issues)),
      ],
    );
  });

  group('with world time (spec 009, RF-12)', () {
    late MockWorldTimeInputsLoader loadWorldTime;
    final inputs = testWorldTimeInputs();

    setUp(() => loadWorldTime = MockWorldTimeInputsLoader());

    ControlsTestBloc buildWithTime() => ControlsTestBloc(
      loadSetup: loadSetup,
      validateTexts: validateTexts,
      logger: logger,
      loadWorldTime: loadWorldTime,
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'the ready game carries the world time',
      setUp: () {
        loads(right(setup));
        when(() => loadWorldTime()).thenAnswer((_) async => inputs);
      },
      build: buildWithTime,
      act: (bloc) => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
      expect: () => [
        ControlsTestState.ready(setup, JoystickSide.left, worldTime: inputs),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'without world time the game opens all the same',
      setUp: () {
        loads(right(setup));
        when(() => loadWorldTime()).thenAnswer((_) async => null);
      },
      build: buildWithTime,
      act: (bloc) => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
      expect: () => [const ControlsTestState.ready(setup, JoystickSide.left)],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'a setup that fails does not load the world time',
      setUp: () => loads(left(const DesignDataFailure(issues))),
      build: buildWithTime,
      act: (bloc) => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
      expect: () => [
        const ControlsTestState.failed(DesignDataFailure(issues)),
      ],
      verify: (_) => verifyNever(() => loadWorldTime()),
    );
  });

  group('the states and the events', () {
    test('compare by value', () {
      expect(
        const ControlsTestState.ready(setup, JoystickSide.left),
        const ControlsTestState.ready(setup, JoystickSide.left),
      );
      expect(
        const ControlsTestState.ready(setup, JoystickSide.left),
        isNot(const ControlsTestState.ready(setup, JoystickSide.right)),
      );
      expect(
        const ControlsTestEvent.opened('a.tmx'),
        const ControlsTestEvent.opened('a.tmx'),
      );
      expect(
        const ControlsTestEvent.sideChanged(JoystickSide.left),
        isNot(const ControlsTestEvent.sideChanged(JoystickSide.right)),
      );
    });
  });
}
