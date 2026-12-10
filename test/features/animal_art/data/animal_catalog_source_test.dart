import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/data/datasources/animal_catalog_source.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

import '../../../support/fake_asset_bundle.dart';

const _path = 'assets/data/animal_art.json';

Map<String, Object?> good() =>
    jsonDecode(File(_path).readAsStringSync()) as Map<String, Object?>;

Future<List<String>> problems(Map<String, Object?> json) async {
  final result = await AnimalCatalogSource(
    bundle: FakeAssetBundle({_path: jsonEncode(json)}),
  ).load();
  final failure = result.getLeft().toNullable()! as DesignDataFailure;
  return failure.issues.map((i) => '${i.path}: ${i.reason}').toList();
}

Map<String, Object?> rules(Map<String, Object?> j) =>
    j['rules']! as Map<String, Object?>;

List<Map<String, Object?>> animals(Map<String, Object?> j) =>
    (j['animals']! as List<Object?>).cast<Map<String, Object?>>();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the real file gives the rules and the two animals', () async {
    final result = await AnimalCatalogSource(
      bundle: FakeAssetBundle({_path: File(_path).readAsStringSync()}),
    ).load();
    final catalog = result.toNullable()!;

    expect(catalog.rules.fps, 12);
    expect(catalog.rules.idleBelowTilesPerSecond, 0.1);
    expect(catalog.rules.playbackMin, 0.8);
    expect(catalog.rules.playbackMax, 1.2);
    expect(catalog.rules.directionHysteresisDegrees, 10);
    expect(catalog.rules.shadowWidthRatio, 0.7);
    expect(catalog.rules.shadowHeightRatio, 0.35);
    expect(catalog.rules.shadowOpacity, 0.35);
    expect(catalog.rules.cullMarginTiles, 1);
    expect(catalog.rules.strideTolerance, 0.1);
    expect(catalog.animals.map((a) => a.id), ['dog', 'hen', 'player']);
    final dog = catalog.byId('dog')!;
    expect(dog.model, 'border-collie');
    expect(dog.heightTiles, 0.6);
    expect(dog.animations.keys, ['idle', 'walk', 'run']);
    expect(dog.animations['run']!.controlsRule, 'dogTilesPerSecond');
    final hen = catalog.byId('hen')!;
    expect(hen.model, 'hen');
    expect(hen.has('run'), isFalse);
    expect(hen.has('eat'), isTrue);
    expect(catalog.byId('cow'), isNull);
  });

  test('a file that is missing is one issue of that file', () async {
    final result = await AnimalCatalogSource(
      bundle: FakeAssetBundle({}),
    ).load();
    final failure = result.getLeft().toNullable()! as DesignDataFailure;
    expect(failure.issues.single.file, 'animal_art.json');
  });

  test('a file that is not JSON or not an object is one issue', () async {
    for (final text in ['{oops', '[1]']) {
      final result = await AnimalCatalogSource(
        bundle: FakeAssetBundle({_path: text}),
      ).load();
      expect(
        (result.getLeft().toNullable()! as DesignDataFailure).issues,
        hasLength(1),
        reason: text,
      );
    }
  });

  test('every value that is missing is told, all together', () async {
    expect(
      await problems({'rules': <String, Object?>{}, 'animals': <Object?>[]}),
      [
        'rules.fps: is required',
        'rules.idleBelowTilesPerSecond: is required',
        'rules.playbackMin: is required',
        'rules.playbackMax: is required',
        'rules.directionHysteresisDegrees: is required',
        'rules.shadowWidthRatio: is required',
        'rules.shadowHeightRatio: is required',
        'rules.shadowOpacity: is required',
        'rules.cullMarginTiles: is required',
        'rules.strideTolerance: is required',
      ],
    );
  });

  test('values out of range are told with their field', () async {
    final j = good();
    rules(j)['fps'] = 0;
    rules(j)['shadowOpacity'] = 1.5;
    rules(j)['directionHysteresisDegrees'] = 30;
    rules(j)['cullMarginTiles'] = -1;
    expect(await problems(j), [
      'rules.fps: must be a positive integer',
      'rules.directionHysteresisDegrees: must be a number from 0 to 22.5',
      'rules.shadowOpacity: must be a number above 0 and up to 1',
      'rules.cullMarginTiles: must be a number of 0 or more',
    ]);
  });

  test('a playback whose most is below its least is told', () async {
    final j = good();
    rules(j)['playbackMin'] = 1.3;
    expect(await problems(j), [
      'rules.playbackMax: must not be less than playbackMin',
    ]);
  });

  test('an animal needs id, model, height and animations', () async {
    final j = good();
    j['animals'] = [<String, Object?>{}];
    expect(await problems(j), [
      'animals[0].id: is required',
      'animals[0].model: is required',
      'animals[0].heightTiles: is required',
      'animals[0].animations: is required',
    ]);
  });

  test(
    'an animal without idle or walk, or with an unknown animation, is told',
    () async {
      final j = good();
      animals(j)[1]['animations'] = <String, Object?>{
        'eat': {'tilesPerSecond': 0},
        'fly': {'tilesPerSecond': 1},
      };
      expect(await problems(j), [
        'animals[1].animations.fly: is not an animation (idle, walk, run, eat)',
        'animals[1].animations.idle: is required',
        'animals[1].animations.walk: is required',
      ]);
    },
  );

  test('a speed needs exactly one of its own value or a rule', () async {
    final j = good();
    final dog = animals(j)[0]['animations']! as Map<String, Object?>;
    dog['idle'] = <String, Object?>{};
    dog['walk'] = {'tilesPerSecond': 1, 'controlsRule': 'walkTilesPerSecond'};
    const why = 'give one of tilesPerSecond or controlsRule';
    expect(await problems(j), [
      'animals[0].animations.idle.tilesPerSecond: $why',
      'animals[0].animations.walk.tilesPerSecond: $why',
    ]);
  });

  test('a rule of the controls that does not exist is told', () async {
    final j = good();
    final dog = animals(j)[0]['animations']! as Map<String, Object?>;
    dog['run'] = {'controlsRule': 'flyTilesPerSecond'};
    dog['walk'] = {'tilesPerSecond': -1};
    const positive = 'must be a number of 0 or more';
    const rules = 'walkTilesPerSecond, runTilesPerSecond, dogTilesPerSecond';
    expect(await problems(j), [
      'animals[0].animations.walk.tilesPerSecond: $positive',
      'animals[0].animations.run.controlsRule: must be one of $rules',
    ]);
  });

  test('two animals with the same id are told', () async {
    final j = good();
    animals(j)[1]['id'] = 'dog';
    expect(await problems(j), ['animals[1].id: is repeated: dog']);
  });
}
