import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/player/data/datasources/player_art_source.dart';
import 'package:querencia/features/player/data/datasources/player_catalog_source.dart';
import 'package:querencia/features/player/data/repositories/player_repository_impl.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/fake_asset_bundle.dart';
import '../../../support/sprite_sheet_json.dart';
import 'player_catalog_source_test.dart' show indexFor, realCatalog;

class _ThrowingCatalogSource extends PlayerCatalogSource {
  @override
  Future<Either<Failure, PlayerCatalog>> load() =>
      throw StateError('nobody expected');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const body = PlayerLayer.body('s1');
  final png = Uint8List.fromList([137, 80, 78, 71, 1, 2, 3]);

  late FakeAppLogger logger;

  FakeAssetBundle bundle({Map<String, String>? texts}) {
    final catalog = realCatalog();
    return FakeAssetBundle(
      {
        PlayerCatalogSource.catalogPath: jsonEncode(catalog),
        PlayerCatalogSource.indexPath: jsonEncode(indexFor(catalog)),
        'assets/player/player-body-s1.json': spriteSheetJson(
          model: 'player-body-s1',
        ),
        ...?texts,
      },
      binary: {
        'assets/player/player-body-s1_body_00.png': ByteData.sublistView(png),
      },
    );
  }

  PlayerRepositoryImpl repositoryOf(
    AssetBundle bundle, {
    PlayerCatalogSource? catalogSource,
  }) => PlayerRepositoryImpl(
    catalogSource: catalogSource ?? PlayerCatalogSource(bundle: bundle),
    artSource: PlayerArtSource(bundle: bundle),
    logger: logger,
  );

  setUp(() => logger = FakeAppLogger());

  group('the paths of the art', () {
    test('are one folder with the JSON of each layer and its atlases', () {
      expect(
        PlayerArtSource.sheetPath(body),
        'assets/player/player-body-s1.json',
      );
      expect(
        PlayerArtSource.atlasPath('player-body-s1_00.png'),
        'assets/player/player-body-s1_00.png',
      );
      expect(PlayerArtSource.folder, 'assets/player');
    });
  });

  group('loadCatalog', () {
    test('reads and checks the catalog with its index', () async {
      final result = await repositoryOf(bundle()).loadCatalog();

      expect(result.toNullable()?.fps, 12);
    });

    test('gives the failure of the catalog as it is', () async {
      final result = await repositoryOf(
        bundle(texts: {PlayerCatalogSource.catalogPath: '{}'}),
      ).loadCatalog();

      expect(result.getLeft().toNullable(), isA<EmptyPlayerCatalogFailure>());
    });

    test('an error nobody expected is a failure of the catalog, and it is '
        'logged', () async {
      final result = await repositoryOf(
        bundle(),
        catalogSource: _ThrowingCatalogSource(),
      ).loadCatalog();

      final failure = result.getLeft().toNullable()! as PlayerCatalogFailure;
      expect(failure.issues.single.file, 'player_catalog.json');
      expect(failure.issues.single.reason, contains('nobody expected'));
      expect(logger.errors, hasLength(1));
    });
  });

  group('loadSheet', () {
    test('reads the JSON of the layer', () async {
      final result = await repositoryOf(bundle()).loadSheet(body);

      expect(result.toNullable()?.model, 'player-body-s1');
    });

    test('a JSON that is not there is the failure of its layer, with the '
        'path', () async {
      const hair = PlayerLayer.hair('short', 's1');

      final result = await repositoryOf(bundle()).loadSheet(hair);

      final failure = result.getLeft().toNullable()!;
      expect(failure.layer, hair);
      expect(failure.detail, contains('assets/player/player-hair-short-s1'));
      expect(logger.errors, hasLength(1));
    });

    test(
      'a JSON that cannot be understood is the failure of its layer',
      () async {
        final result = await repositoryOf(
          bundle(texts: {'assets/player/player-body-s1.json': '{nope'}),
        ).loadSheet(body);

        final failure = result.getLeft().toNullable()!;
        expect(failure.layer, body);
        expect(failure.detail, contains('not valid'));
        expect(failure.cause, isNotNull);
        expect(logger.errors, hasLength(1));
      },
    );
  });

  group('loadAtlas', () {
    test('reads the bytes of the atlas', () async {
      final result = await repositoryOf(
        bundle(),
      ).loadAtlas(body, 'player-body-s1_body_00.png');

      expect(result.toNullable(), png);
    });

    test('an atlas that is not there is the failure of its layer, with the '
        'path', () async {
      final result = await repositoryOf(
        bundle(),
      ).loadAtlas(body, 'player-body-s1_body_07.png');

      final failure = result.getLeft().toNullable()!;
      expect(failure.layer, body);
      expect(failure.detail, contains('assets/player/player-body-s1_body_07'));
      expect(logger.errors, hasLength(1));
    });
  });
}
