import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/camera/data/datasources/camera_rules_source.dart';
import 'package:querencia/features/controls/data/datasources/action_rules_source.dart';
import 'package:querencia/features/controls/data/datasources/controls_rules_source.dart';
import 'package:querencia/features/controls/data/repositories/controls_repository_impl.dart';
import 'package:querencia/features/controls/domain/usecases/load_controls_setup.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/map/data/datasources/asset_map_source.dart';
import 'package:querencia/features/map/data/datasources/map_document_parser.dart';
import 'package:querencia/features/map/data/datasources/map_rules_source.dart';
import 'package:querencia/features/map/data/repositories/map_repository_impl.dart';
import 'package:querencia/features/map/domain/usecases/load_map.dart';

import '../support/fake_app_logger.dart';
import '../support/fake_asset_bundle.dart';
import '../support/map_files_check.dart';

/// The whole way that the game takes to start, with the real files of the game
/// read from the disk: the repositories, the sources, the parser, the
/// validator and the use cases. If a file of design data or the big map stops
/// being valid, the continuous integration blocks the change.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// A bundle with the real files, in the place where the app has them. The
  /// [change] is applied to the text of the big map.
  FakeAssetBundle bundleOf({
    String Function(String)? changeMap,
    String Function(String)? changeControls,
  }) {
    final map = File('assets/tiles/$bigMapFile').readAsStringSync();
    final controls = File('assets/data/controls_rules.json').readAsStringSync();
    return FakeAssetBundle.withManifest(
      {
        'assets/data/map_rules.json': File(
          'assets/data/map_rules.json',
        ).readAsStringSync(),
        'assets/data/controls_rules.json': (changeControls ?? (s) => s)(
          controls,
        ),
        'assets/data/camera_rules.json': File(
          'assets/data/camera_rules.json',
        ).readAsStringSync(),
        'assets/data/action_rules.json': File(
          'assets/data/action_rules.json',
        ).readAsStringSync(),
        'assets/tiles/$bigMapFile': (changeMap ?? (s) => s)(map),
      },
      [
        for (final file in Directory(
          'assets/tiles',
        ).listSync().whereType<File>())
          'assets/tiles/${file.uri.pathSegments.last}',
      ],
    );
  }

  LoadControlsSetup useCaseOn(FakeAssetBundle bundle) => LoadControlsSetup(
    loadMap: LoadMap(
      MapRepositoryImpl(
        rulesSource: MapRulesSource(bundle: bundle),
        mapSource: AssetMapSource(bundle: bundle),
        parser: const MapDocumentParser(),
        logger: FakeAppLogger(),
      ),
    ),
    repository: ControlsRepositoryImpl(
      controlsSource: ControlsRulesSource(bundle: bundle),
      cameraSource: CameraRulesSource(bundle: bundle),
      actionSource: ActionRulesSource(bundle: bundle),
      logger: FakeAppLogger(),
    ),
  );

  Future<List<String>> problemsOf(FakeAssetBundle bundle) async {
    final result = await useCaseOn(bundle)(
      const LoadControlsSetupParams(fileName: bigMapFile),
    );
    final failure = result.getLeft().toNullable();
    expect(failure, isA<DesignDataFailure>());
    return (failure! as DesignDataFailure).issues
        .map((i) => '${i.file} · ${i.path} · ${i.reason}')
        .toList();
  }

  group('the real files of the game', () {
    test('give a setup: the big map and the three sets of rules', () async {
      final result = await useCaseOn(bundleOf())(
        const LoadControlsSetupParams(fileName: bigMapFile),
      );

      final setup = result.getRight().toNullable()!;
      expect(setup.action.useAction.id, 'use');
      expect(setup.map.fileName, bigMapFile);
      expect(setup.map.widthInTiles, 48);
      expect(setup.map.heightInTiles, 36);
      expect(setup.map.walkable, isNotNull);
      expect(setup.map.drawing, isNotNull);
      expect(setup.map.start, isNotNull);
      expect(setup.controls.holdMilliseconds, 200);
      expect(setup.camera.followerWeight, 0.25);
    });

    test('give the objects and the blocked zones of the map', () async {
      final setup = (await useCaseOn(bundleOf())(
        const LoadControlsSetupParams(fileName: bigMapFile),
      )).getRight().toNullable()!;

      expect(setup.map.objects.where((o) => o.name == 'casa'), hasLength(1));
      expect(setup.map.collisions.length, greaterThanOrEqualTo(8));
      // The walkable zone adds its four triangles.
      expect(setup.map.blockedZones.length, setup.map.collisions.length + 4);
    });

    test('a big map with its zone too near the border is reported with file, '
        'layer and reason', () async {
      final problems = await problemsOf(
        bundleOf(
          changeMap: (s) => s.replaceFirst(
            RegExp(r'name="transitable" x="\d+"'),
            'name="transitable" x="100"',
          ),
        ),
      );

      expect(problems, hasLength(1));
      expect(
        problems.single,
        startsWith('$bigMapFile · limites["transitable"] · '),
      );
    });

    test('a wrong map and wrong rules are reported together', () async {
      final problems = await problemsOf(
        bundleOf(
          changeMap: (s) =>
              s.replaceFirst('staggeraxis="y"', 'staggeraxis="x"'),
          changeControls: (s) => s.replaceFirst(
            '"holdMilliseconds": 200',
            '"holdMilliseconds": 0',
          ),
        ),
      );

      expect(
        problems,
        contains(
          'controls_rules.json · holdMilliseconds · must be a positive integer',
        ),
      );
      expect(
        problems,
        contains(
          '$bigMapFile · staggeraxis · '
          'must shift rows (y) but shifts columns (x)',
        ),
      );
    });

    test('a map that is not there is an issue of its file', () async {
      final bundle = FakeAssetBundle.withManifest({
        'assets/data/map_rules.json': File(
          'assets/data/map_rules.json',
        ).readAsStringSync(),
        'assets/data/controls_rules.json': File(
          'assets/data/controls_rules.json',
        ).readAsStringSync(),
        'assets/data/camera_rules.json': File(
          'assets/data/camera_rules.json',
        ).readAsStringSync(),
        'assets/data/action_rules.json': File(
          'assets/data/action_rules.json',
        ).readAsStringSync(),
      }, const []);

      final problems = await problemsOf(bundle);

      expect(problems.single, startsWith('$bigMapFile ·  · cannot be read'));
    });
  });
}
