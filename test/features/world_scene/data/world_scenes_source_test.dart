import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/world_scene/data/datasources/world_scenes_source.dart';

import '../../../support/fake_asset_bundle.dart';

const _path = 'assets/data/world_scenes.json';

Map<String, Object?> good() =>
    jsonDecode(File(_path).readAsStringSync()) as Map<String, Object?>;

Map<String, Object?> hen(Map<String, Object?> j) =>
    j['hen']! as Map<String, Object?>;

List<Map<String, Object?>> scenes(Map<String, Object?> j) =>
    (j['scenes']! as List<Object?>).cast<Map<String, Object?>>();

Future<List<String>> problems(Map<String, Object?> json) async {
  final result = await WorldScenesSource(
    bundle: FakeAssetBundle({_path: jsonEncode(json)}),
  ).load();
  final failure = result.getLeft().toNullable()! as DesignDataFailure;
  return failure.issues.map((i) => '${i.path}: ${i.reason}').toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the real file gives the rules of the hens and the big map', () async {
    final result = await WorldScenesSource(
      bundle: FakeAssetBundle({_path: File(_path).readAsStringSync()}),
    ).load();
    final world = result.toNullable()!;

    expect(world.hen.restMinSeconds, 2);
    expect(world.hen.restMaxSeconds, 6);
    expect(world.hen.walkMaxTiles, 3);
    expect(world.hen.eatMinSeconds, 1);
    expect(world.hen.eatMaxSeconds, 3);
    expect(world.hen.restWeight, 50);
    expect(world.hen.walkWeight, 30);
    expect(world.hen.eatWeight, 20);
    expect(world.hen.recomputeSeconds, 2);
    expect(world.hen.separationTiles, 0.5);
    final map = world.byId('mapa_grande')!;
    expect(map.henCount, inInclusiveRange(0, 29));
    expect(world.byId('nowhere'), isNull);
  });

  test('a file that is missing is one issue of that file', () async {
    final result = await WorldScenesSource(bundle: FakeAssetBundle({})).load();
    final failure = result.getLeft().toNullable()! as DesignDataFailure;
    expect(failure.issues.single.file, 'world_scenes.json');
  });

  test('every value that is missing is told, all together', () async {
    expect(
      await problems({'hen': <String, Object?>{}, 'scenes': <Object?>[]}),
      [
        'hen.restMinSeconds: is required',
        'hen.restMaxSeconds: is required',
        'hen.walkMaxTiles: is required',
        'hen.eatMinSeconds: is required',
        'hen.eatMaxSeconds: is required',
        'hen.restWeight: is required',
        'hen.walkWeight: is required',
        'hen.eatWeight: is required',
        'hen.recomputeSeconds: is required',
        'hen.separationTiles: is required',
      ],
    );
  });

  test('a longest time below the shortest is told', () async {
    final j = good();
    hen(j)['restMaxSeconds'] = 1;
    hen(j)['eatMaxSeconds'] = 0.5;
    expect(await problems(j), [
      'hen.restMaxSeconds: must not be less than restMinSeconds',
      'hen.eatMaxSeconds: must not be less than eatMinSeconds',
    ]);
  });

  test(
    'weights that are all 0 are told, one of them being 0 is fine',
    () async {
      final ok = good();
      hen(ok)['restWeight'] = 0;
      final result = await WorldScenesSource(
        bundle: FakeAssetBundle({_path: jsonEncode(ok)}),
      ).load();
      expect(result.isRight(), isTrue);

      final j = good();
      for (final k in ['restWeight', 'walkWeight', 'eatWeight']) {
        hen(j)[k] = 0;
      }
      expect(await problems(j), [
        'hen.restWeight: the three weights cannot all be 0',
      ]);
    },
  );

  test('a scene needs id, hen count and seed, and at most 29 hens', () async {
    final j = good();
    j['scenes'] = [
      <String, Object?>{},
      {'id': 'a', 'henCount': 30, 'seed': 1},
      {'id': 'b', 'henCount': -1, 'seed': 1},
    ];
    expect(await problems(j), [
      'scenes[0].id: is required',
      'scenes[0].henCount: is required',
      'scenes[0].seed: is required',
      'scenes[1].henCount: must be 29 or fewer',
      'scenes[2].henCount: must be a whole number of 0 or more',
    ]);
  });

  test('two scenes with the same id are told', () async {
    final j = good();
    j['scenes'] = [
      {'id': 'a', 'henCount': 1, 'seed': 1},
      {'id': 'a', 'henCount': 2, 'seed': 2},
    ];
    expect(await problems(j), ['scenes[1].id: is repeated: a']);
  });
}
