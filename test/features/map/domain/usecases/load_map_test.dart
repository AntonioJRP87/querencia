import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/usecases/load_map.dart';

import '../../../../support/mock_map_repository.dart';

void main() {
  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 1,
    cameraMarginVerticalTiles: 1,
  );

  const house = MapObject(
    id: 1,
    name: 'casa',
    graphicId: 2,
    base: MapPoint(x: 4, y: 5),
    order: 0,
  );

  const wall = CollisionShape(
    points: [
      MapPoint(x: 4, y: 4),
      MapPoint(x: 6, y: 4),
      MapPoint(x: 6, y: 6),
      MapPoint(x: 4, y: 6),
    ],
  );

  const document = MapDocument(
    fileName: 'mapa_prueba.tmx',
    orientation: MapOrientation.isometric,
    tileWidth: 256,
    tileHeight: 128,
    widthInTiles: 12,
    heightInTiles: 12,
    layers: [
      MapLayerInfo(name: 'suelo', kind: MapLayerKind.tiles),
      MapLayerInfo(name: 'objetos', kind: MapLayerKind.objects),
      MapLayerInfo(name: 'colisiones', kind: MapLayerKind.objects),
    ],
    objects: [house],
    collisions: [wall],
    start: MapPoint(x: 2, y: 2),
  );

  late MockMapRepository repository;
  late LoadMap loadMap;

  setUp(() {
    repository = MockMapRepository();
    loadMap = LoadMap(repository);
    when(() => repository.loadRules()).thenAnswer((_) async => right(rules));
    when(
      () => repository.loadDocument(any()),
    ).thenAnswer((_) async => right(document));
  });

  Future<Either<Failure, WorldMap>> run({
    String fileName = 'mapa_prueba.tmx',
    bool requireStart = false,
    bool requireWalkable = false,
  }) => loadMap(
    LoadMapParams(
      fileName: fileName,
      requireStart: requireStart,
      requireWalkable: requireWalkable,
    ),
  );

  DesignDataIssue issue(String file, String path, String reason) =>
      DesignDataIssue(file: file, path: path, reason: reason);

  group('a valid map', () {
    test('becomes the map of the game, with everything it has', () async {
      final map = (await run()).getRight().toNullable()!;

      expect(map.fileName, 'mapa_prueba.tmx');
      expect(map.widthInTiles, 12);
      expect(map.heightInTiles, 12);
      expect(map.rules, rules);
      expect(map.objects, [house]);
      expect(map.collisions, [wall]);
      expect(map.start, const MapPoint(x: 2, y: 2));
    });

    test('asks for the file it is given', () async {
      await run(fileName: 'otro.tmx');

      verify(() => repository.loadDocument('otro.tmx')).called(1);
    });

    test('is the same when the start is required and it has one', () async {
      final map = (await run(requireStart: true)).getRight().toNullable();

      expect(map, isNotNull);
    });

    test('a map with no start is valid if the start is not required', () async {
      when(
        () => repository.loadDocument(any()),
      ).thenAnswer((_) async => right(document.copyWith(start: null)));

      final map = (await run()).getRight().toNullable()!;

      expect(map.start, isNull);
    });

    test(
      'a map with no blocked zones and no objects is valid (empty)',
      () async {
        when(() => repository.loadDocument(any())).thenAnswer(
          (_) async => right(
            document.copyWith(objects: const [], collisions: const []),
          ),
        );

        final map = (await run()).getRight().toNullable()!;

        expect(map.objects, isEmpty);
        expect(map.collisions, isEmpty);
      },
    );
  });

  group('a map that is not valid', () {
    test('gives all its issues together', () async {
      when(() => repository.loadDocument(any())).thenAnswer(
        (_) async => right(
          document.copyWith(
            orientation: MapOrientation.orthogonal,
            tileWidth: 128,
            layers: [document.layers.first],
            missingImages: ['casa.png'],
          ),
        ),
      );

      final failure =
          (await run()).getLeft().toNullable()! as DesignDataFailure;

      expect(failure.issues.map((i) => i.path), [
        'orientation',
        'tilewidth',
        'layer "objetos"',
        'layer "colisiones"',
        'image "casa.png"',
      ]);
      expect(failure.issues.map((i) => i.file).toSet(), {'mapa_prueba.tmx'});
    });

    test('uses the rules to know what the tile has to measure', () async {
      when(() => repository.loadRules()).thenAnswer(
        (_) async => right(rules.copyWith(renderScale: 1)),
      );

      final failure =
          (await run()).getLeft().toNullable()! as DesignDataFailure;

      expect(failure.issues.map((i) => i.path), ['tilewidth', 'tileheight']);
    });

    test('without a start, when it is required, says so', () async {
      when(
        () => repository.loadDocument(any()),
      ).thenAnswer((_) async => right(document.copyWith(start: null)));

      final failure =
          (await run(requireStart: true)).getLeft().toNullable()!
              as DesignDataFailure;

      expect(failure.issues.single.path, 'inicio');
    });
  });

  group('a file that cannot be read', () {
    final unreadableMap = DesignDataFailure([
      issue('mapa_prueba.tmx', '', 'is not valid TMX: broken'),
    ]);
    final unreadableRules = DesignDataFailure([
      issue('map_rules.json', 'renderScale', 'is required'),
    ]);

    test('the map: its issues are the failure', () async {
      when(
        () => repository.loadDocument(any()),
      ).thenAnswer((_) async => left(unreadableMap));

      expect((await run()).getLeft().toNullable(), unreadableMap);
    });

    test('the rules: its issues are the failure', () async {
      when(
        () => repository.loadRules(),
      ).thenAnswer((_) async => left(unreadableRules));

      expect((await run()).getLeft().toNullable(), unreadableRules);
    });

    test('both: the issues of the two come together, rules first', () async {
      when(
        () => repository.loadDocument(any()),
      ).thenAnswer((_) async => left(unreadableMap));
      when(
        () => repository.loadRules(),
      ).thenAnswer((_) async => left(unreadableRules));

      final failure =
          (await run()).getLeft().toNullable()! as DesignDataFailure;

      expect(failure.issues, [
        ...unreadableRules.issues,
        ...unreadableMap.issues,
      ]);
    });

    test('a failure that is not about the data is returned as it is', () async {
      const storage = StorageFailure('cannot read');
      when(
        () => repository.loadDocument(any()),
      ).thenAnswer((_) async => left(storage));

      expect((await run()).getLeft().toNullable(), storage);
    });

    test('without the rules the map is not judged', () async {
      when(
        () => repository.loadRules(),
      ).thenAnswer((_) async => left(unreadableRules));
      when(() => repository.loadDocument(any())).thenAnswer(
        (_) async =>
            right(document.copyWith(orientation: MapOrientation.other)),
      );

      final failure =
          (await run()).getLeft().toNullable()! as DesignDataFailure;

      // Only the issue of the rules: nothing about the map.
      expect(failure.issues, unreadableRules.issues);
    });
  });

  group('a staggered map', () {
    final staggered = document.copyWith(
      fileName: 'mapa_grande.tmx',
      orientation: MapOrientation.staggered,
      staggerAxis: MapStaggerAxis.rows,
      widthInTiles: 48,
      heightInTiles: 36,
      layers: [
        ...document.layers,
        const MapLayerInfo(name: 'limites', kind: MapLayerKind.objects),
      ],
      objects: const [],
      collisions: const [wall],
      // Shifted: the wall of the isometric map is not where it starts.
      start: const MapPoint(x: 11.71875, y: 3.90625),
      walkableRect: const ScreenRect(
        left: 256,
        top: 256,
        right: 12160,
        bottom: 2112,
      ),
    );

    void serve(MapDocument map) => when(
      () => repository.loadDocument(any()),
    ).thenAnswer((_) async => right(map));

    test(
      'has its walkable zone in pixels of the screen, with its limits',
      () async {
        serve(staggered);

        final map = (await run(
          requireStart: true,
          requireWalkable: true,
        )).getRight().toNullable()!;

        expect(
          map.walkable!.screenRect,
          const ScreenRect(left: 128, top: 128, right: 6080, bottom: 1056),
        );
        expect(map.bounds.x0, closeTo(3, 1e-9));
        expect(map.bounds.y0, closeTo(-45.5, 1e-9));
        expect(map.bounds.x1, closeTo(64, 1e-9));
        expect(map.bounds.y1, closeTo(15.5, 1e-9));
      },
    );

    test('blocks the collisions of the file and the four triangles', () async {
      serve(staggered);

      final map = (await run(requireWalkable: true)).getRight().toNullable()!;

      expect(map.collisions, [wall]);
      expect(map.blockedZones, hasLength(5));
      expect(map.blockedZones.first, wall);
    });

    test('has the rectangle that it is drawn in', () async {
      serve(staggered);

      final map = (await run()).getRight().toNullable()!;

      expect(
        map.drawing,
        const ScreenRect(left: 0, top: 0, right: 6208, bottom: 1184),
      );
    });

    test('an isometric map has no drawing', () async {
      final map = (await run()).getRight().toNullable()!;

      expect(map.drawing, isNull);
    });

    test(
      'keeps the zone when it is there even if it is not required',
      () async {
        serve(staggered);

        final map = (await run()).getRight().toNullable()!;

        expect(map.walkable, isNotNull);
      },
    );

    test(
      'is a map like any other when it has no zone and none is required',
      () async {
        serve(staggered.copyWith(walkableRect: null, layers: document.layers));

        final map = (await run()).getRight().toNullable()!;

        expect(map.walkable, isNull);
        expect(map.blockedZones, [wall]);
      },
    );

    test(
      'without a zone, when it is required, is a map that is not valid',
      () async {
        serve(staggered.copyWith(walkableRect: null));

        final failure =
            (await run(requireWalkable: true)).getLeft().toNullable()!
                as DesignDataFailure;

        expect(failure.issues, [
          issue('mapa_grande.tmx', 'limites["transitable"]', 'is required'),
        ]);
      },
    );

    test('an isometric map cannot be asked for a walkable zone', () async {
      final failure =
          (await run(requireWalkable: true)).getLeft().toNullable()!
              as DesignDataFailure;

      expect(failure.issues.map((i) => i.path), [
        'orientation',
        'layer "limites"',
      ]);
    });
  });
}
