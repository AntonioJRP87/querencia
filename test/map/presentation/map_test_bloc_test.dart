import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/usecases/load_map.dart';
import 'package:querencia/features/map/presentation/bloc/map_test_bloc.dart';

import '../../support/fake_app_logger.dart';
import '../../support/world_time_inputs_fixture.dart';

class _MockLoadMap extends Mock implements LoadMap {}

void main() {
  late _MockLoadMap loadMap;
  late FakeAppLogger logger;

  const map = WorldMap(
    fileName: 'mapa_prueba.tmx',
    widthInTiles: 12,
    heightInTiles: 12,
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
  );
  const issues = [
    DesignDataIssue(
      file: 'mapa_prueba.tmx',
      path: 'layer "colisiones"',
      reason: 'is required',
    ),
    DesignDataIssue(
      file: 'mapa_prueba.tmx',
      path: 'image "casa.png"',
      reason: 'does not exist',
    ),
  ];

  setUpAll(() => registerFallbackValue(const LoadMapParams(fileName: 'x')));

  setUp(() {
    loadMap = _MockLoadMap();
    logger = FakeAppLogger();
  });

  MapTestBloc build() => MapTestBloc(loadMap: loadMap, logger: logger);

  group('MapTestBloc', () {
    test('starts loading', () {
      expect(build().state, const MapTestState.loading());
    });

    blocTest<MapTestBloc, MapTestState>(
      'loading → ready when the map is valid',
      build: () {
        when(() => loadMap(any())).thenAnswer((_) async => right(map));
        return build();
      },
      act: (bloc) => bloc.add(const MapTestOpened('mapa_prueba.tmx')),
      expect: () => [const MapTestState.ready(map)],
      verify: (_) {
        verify(
          () => loadMap(
            const LoadMapParams(
              fileName: 'mapa_prueba.tmx',
              requireStart: true,
            ),
          ),
        ).called(1);
        expect(logger.errors, isEmpty);
      },
    );

    blocTest<MapTestBloc, MapTestState>(
      'loading → failed with every issue logged when the map is not valid',
      build: () {
        when(
          () => loadMap(any()),
        ).thenAnswer((_) async => left(const DesignDataFailure(issues)));
        return build();
      },
      act: (bloc) => bloc.add(const MapTestOpened('mapa_prueba.tmx')),
      expect: () => [const MapTestState.failed(DesignDataFailure(issues))],
      verify: (_) {
        expect(logger.errors, hasLength(2));
        expect(
          logger.errors.map((e) => e.message).join('\n'),
          allOf(
            contains('mapa_prueba.tmx · layer "colisiones" · is required'),
            contains('mapa_prueba.tmx · image "casa.png" · does not exist'),
          ),
        );
      },
    );

    blocTest<MapTestBloc, MapTestState>(
      'loading → failed with a failure of another kind, logged once',
      build: () {
        when(
          () => loadMap(any()),
        ).thenAnswer((_) async => left(const UnexpectedFailure('boom')));
        return build();
      },
      act: (bloc) => bloc.add(const MapTestOpened('mapa_prueba.tmx')),
      expect: () => [const MapTestState.failed(UnexpectedFailure('boom'))],
      verify: (_) {
        expect(logger.errors, hasLength(1));
        expect(logger.errors.single.message, contains('boom'));
      },
    );

    blocTest<MapTestBloc, MapTestState>(
      'opening again after a failure shows the loading again',
      build: () {
        var calls = 0;
        when(() => loadMap(any())).thenAnswer(
          (_) async =>
              calls++ == 0 ? left(const UnexpectedFailure('boom')) : right(map),
        );
        return build();
      },
      act: (bloc) async {
        bloc.add(const MapTestOpened('mapa_prueba.tmx'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const MapTestOpened('mapa_prueba.tmx'));
      },
      expect: () => [
        const MapTestState.failed(UnexpectedFailure('boom')),
        const MapTestState.loading(),
        const MapTestState.ready(map),
      ],
    );
  });

  group('with world time (spec 009, RF-12)', () {
    late MockWorldTimeInputsLoader loadWorldTime;
    final inputs = testWorldTimeInputs();

    setUp(() => loadWorldTime = MockWorldTimeInputsLoader());

    blocTest<MapTestBloc, MapTestState>(
      'the ready map carries the world time',
      build: () {
        when(() => loadMap(any())).thenAnswer((_) async => right(map));
        when(() => loadWorldTime()).thenAnswer((_) async => inputs);
        return MapTestBloc(
          loadMap: loadMap,
          logger: logger,
          loadWorldTime: loadWorldTime,
        );
      },
      act: (bloc) => bloc.add(const MapTestOpened('mapa_prueba.tmx')),
      expect: () => [MapTestState.ready(map, worldTime: inputs)],
    );

    blocTest<MapTestBloc, MapTestState>(
      'without world time the map opens all the same',
      build: () {
        when(() => loadMap(any())).thenAnswer((_) async => right(map));
        when(() => loadWorldTime()).thenAnswer((_) async => null);
        return MapTestBloc(
          loadMap: loadMap,
          logger: logger,
          loadWorldTime: loadWorldTime,
        );
      },
      act: (bloc) => bloc.add(const MapTestOpened('mapa_prueba.tmx')),
      expect: () => [const MapTestState.ready(map)],
    );

    blocTest<MapTestBloc, MapTestState>(
      'a map that fails does not load the world time',
      build: () {
        when(
          () => loadMap(any()),
        ).thenAnswer((_) async => left(const DesignDataFailure(issues)));
        return MapTestBloc(
          loadMap: loadMap,
          logger: logger,
          loadWorldTime: loadWorldTime,
        );
      },
      act: (bloc) => bloc.add(const MapTestOpened('mapa_prueba.tmx')),
      expect: () => [const MapTestState.failed(DesignDataFailure(issues))],
      verify: (_) => verifyNever(() => loadWorldTime()),
    );
  });
}
