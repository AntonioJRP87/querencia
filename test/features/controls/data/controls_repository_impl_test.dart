import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/camera/data/datasources/camera_rules_source.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/controls/data/datasources/action_rules_source.dart';
import 'package:querencia/features/controls/data/datasources/controls_rules_source.dart';
import 'package:querencia/features/controls/data/repositories/controls_repository_impl.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/fake_asset_bundle.dart';

/// A source that fails in a way nobody expected, as a bug of the platform
/// could.
class _ExplodingControlsSource extends ControlsRulesSource {
  @override
  Future<Either<Failure, ControlsRules>> load() => throw StateError('boom');
}

class _ExplodingActionSource extends ActionRulesSource {
  @override
  Future<Either<Failure, ActionRules>> load() => throw StateError('pow');
}

class _ExplodingCameraSource extends CameraRulesSource {
  @override
  Future<Either<Failure, CameraRules>> load() => throw StateError('bang');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const controlsPath = 'assets/data/controls_rules.json';
  const cameraPath = 'assets/data/camera_rules.json';
  const actionPath = 'assets/data/action_rules.json';

  late FakeAppLogger logger;

  setUp(() => logger = FakeAppLogger());

  FakeAssetBundle realFiles() => FakeAssetBundle({
    controlsPath: File(controlsPath).readAsStringSync(),
    cameraPath: File(cameraPath).readAsStringSync(),
    actionPath: File(actionPath).readAsStringSync(),
  });

  ControlsRepositoryImpl repositoryOn(FakeAssetBundle bundle) =>
      ControlsRepositoryImpl(
        controlsSource: ControlsRulesSource(bundle: bundle),
        cameraSource: CameraRulesSource(bundle: bundle),
        actionSource: ActionRulesSource(bundle: bundle),
        logger: logger,
      );

  DesignDataFailure dataFailure(Either<Failure, Object?> result) =>
      result.getLeft().toNullable()! as DesignDataFailure;

  group('the rules of the controls', () {
    test('are the ones of the real file of the game', () async {
      final result = await repositoryOn(realFiles()).loadControlsRules();

      final rules = result.getRight().toNullable()!;
      expect(rules.joystickBaseDp, 112);
      expect(rules.joystickThumbDp, 48);
      expect(rules.holdMilliseconds, 200);
      expect(rules.tapSlopDp, 8);
      expect(rules.dogMinTiles, 2);
      expect(rules.dogMaxTiles, 3);
    });

    test('are read from the file of the controls and nothing else', () async {
      final bundle = realFiles();

      await repositoryOn(bundle).loadControlsRules();

      expect(bundle.requested, [controlsPath]);
    });

    test('that are not there are an issue of their file', () async {
      final result = await repositoryOn(
        FakeAssetBundle({cameraPath: '{}'}),
      ).loadControlsRules();

      final failure = dataFailure(result);
      expect(failure.issues, hasLength(1));
      expect(failure.issues.single.file, 'controls_rules.json');
      expect(failure.issues.single.reason, startsWith('cannot be read'));
    });

    test('with wrong values are an issue for each of them', () async {
      final result = await repositoryOn(
        FakeAssetBundle({controlsPath: '{"holdMilliseconds": 0}'}),
      ).loadControlsRules();

      final failure = dataFailure(result);
      expect(failure.issues.length, greaterThan(1));
      expect(
        failure.issues.map((i) => '${i.path}: ${i.reason}'),
        contains('holdMilliseconds: must be a positive integer'),
      );
      expect(failure.issues.map((i) => i.file).toSet(), {
        'controls_rules.json',
      });
    });

    test('that are not JSON are an issue of their file', () async {
      final result = await repositoryOn(
        FakeAssetBundle({controlsPath: 'not json'}),
      ).loadControlsRules();

      expect(
        dataFailure(result).issues.single.reason,
        startsWith('is not valid JSON'),
      );
    });

    test(
      'whose source fails unexpectedly are an issue, and it is logged',
      () async {
        final repository = ControlsRepositoryImpl(
          controlsSource: _ExplodingControlsSource(),
          cameraSource: CameraRulesSource(bundle: realFiles()),
          actionSource: ActionRulesSource(bundle: realFiles()),
          logger: logger,
        );

        final result = await repository.loadControlsRules();

        final issue = dataFailure(result).issues.single;
        expect(issue.file, 'controls_rules.json');
        expect(issue.path, '');
        expect(issue.reason, contains('boom'));
        expect(logger.errors, hasLength(1));
      },
    );
  });

  group('the rules of the camera', () {
    test('are the ones of the real file of the game', () async {
      final result = await repositoryOn(realFiles()).loadCameraRules();

      final rules = result.getRight().toNullable()!;
      expect(rules.zoom, 1);
      expect(rules.settleSeconds, 0.3);
      expect(rules.centralZoneFraction, 0.5);
      expect(rules.followerWeight, 0.25);
    });

    test('are read from the file of the camera and nothing else', () async {
      final bundle = realFiles();

      await repositoryOn(bundle).loadCameraRules();

      expect(bundle.requested, [cameraPath]);
    });

    test('that are not there are an issue of their file', () async {
      final result = await repositoryOn(
        FakeAssetBundle({controlsPath: '{}'}),
      ).loadCameraRules();

      final failure = dataFailure(result);
      expect(failure.issues.single.file, 'camera_rules.json');
      expect(failure.issues.single.reason, startsWith('cannot be read'));
    });

    test('with wrong values are an issue for each of them', () async {
      final result = await repositoryOn(
        FakeAssetBundle({cameraPath: '{"zoom": 0, "followerWeight": 2}'}),
      ).loadCameraRules();

      final paths = dataFailure(result).issues.map((i) => i.path);
      expect(paths, containsAll(['zoom', 'followerWeight']));
    });

    test(
      'whose source fails unexpectedly are an issue, and it is logged',
      () async {
        final repository = ControlsRepositoryImpl(
          controlsSource: ControlsRulesSource(bundle: realFiles()),
          cameraSource: _ExplodingCameraSource(),
          actionSource: ActionRulesSource(bundle: realFiles()),
          logger: logger,
        );

        final result = await repository.loadCameraRules();

        final issue = dataFailure(result).issues.single;
        expect(issue.file, 'camera_rules.json');
        expect(issue.reason, contains('bang'));
        expect(logger.errors, hasLength(1));
      },
    );
  });

  group('the rules of the action', () {
    test('are the ones of the real file of the game', () async {
      final result = await repositoryOn(realFiles()).loadActionRules();

      final rules = result.getRight().toNullable()!;
      expect(rules.reachTiles, 1.5);
      expect(rules.animalReachTiles, 2);
      expect(rules.coneDegrees, 90);
      expect(rules.actions.map((a) => a.objectName), ['casa', 'seta', 'perro']);
    });

    test('are read from the file of the action and nothing else', () async {
      final bundle = realFiles();

      await repositoryOn(bundle).loadActionRules();

      expect(bundle.requested, [actionPath]);
    });

    test('that are not there are an issue of their file', () async {
      final result = await repositoryOn(
        FakeAssetBundle({cameraPath: '{}'}),
      ).loadActionRules();

      final failure = dataFailure(result);
      expect(failure.issues.single.file, 'action_rules.json');
      expect(failure.issues.single.reason, startsWith('cannot be read'));
    });

    test('with wrong values are an issue for each of them', () async {
      final result = await repositoryOn(
        FakeAssetBundle({actionPath: '{"reachTiles": 0}'}),
      ).loadActionRules();

      final failure = dataFailure(result);
      expect(failure.issues.length, greaterThan(1));
      expect(
        failure.issues.map((i) => '${i.path}: ${i.reason}'),
        contains('reachTiles: must be a positive number'),
      );
      expect(failure.issues.map((i) => i.file).toSet(), {'action_rules.json'});
    });

    test(
      'whose source fails unexpectedly are an issue, and it is logged',
      () async {
        final repository = ControlsRepositoryImpl(
          controlsSource: ControlsRulesSource(bundle: realFiles()),
          cameraSource: CameraRulesSource(bundle: realFiles()),
          actionSource: _ExplodingActionSource(),
          logger: logger,
        );

        final result = await repository.loadActionRules();

        final issue = dataFailure(result).issues.single;
        expect(issue.file, 'action_rules.json');
        expect(issue.path, '');
        expect(issue.reason, contains('pow'));
        expect(logger.errors, hasLength(1));
      },
    );
  });

  group('both of them', () {
    test(
      'are independent: one that is wrong does not stop the other',
      () async {
        final repository = repositoryOn(
          FakeAssetBundle({
            controlsPath: '{}',
            cameraPath: File(cameraPath).readAsStringSync(),
          }),
        );

        final controls = await repository.loadControlsRules();
        final camera = await repository.loadCameraRules();

        expect(controls.isLeft(), isTrue);
        expect(camera.isRight(), isTrue);
      },
    );

    test('give the same rules each time they are asked for', () async {
      final repository = repositoryOn(realFiles());

      final first = await repository.loadControlsRules();
      final second = await repository.loadControlsRules();
      final cameraFirst = await repository.loadCameraRules();
      final cameraSecond = await repository.loadCameraRules();

      expect(first, second);
      expect(cameraFirst, cameraSecond);
    });
  });
}
