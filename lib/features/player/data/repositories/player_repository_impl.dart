import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/animal_art/data/models/sprite_sheet_parser.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/player/data/datasources/player_art_source.dart';
import 'package:querencia/features/player/data/datasources/player_catalog_source.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/repositories/player_repository.dart';

/// [PlayerRepository] that reads the catalog and the art that come with the
/// app.
///
/// A JSON or an atlas that cannot be read or understood is a
/// [PlayerArtFailure] that names the layer and the path, and it is logged
/// (RF-22). An error nobody expected while reading the catalog is logged and
/// comes back as a [PlayerCatalogFailure], so nothing is thrown towards the
/// use cases.
class PlayerRepositoryImpl implements PlayerRepository {
  /// Creates the repository.
  const PlayerRepositoryImpl({
    required this._catalogSource,
    required this._artSource,
    required this._logger,
    this._parser = const SpriteSheetParser(),
  });

  final PlayerCatalogSource _catalogSource;
  final PlayerArtSource _artSource;
  final AppLogger _logger;
  final SpriteSheetParser _parser;

  @override
  Future<Either<Failure, PlayerCatalog>> loadCatalog() async {
    try {
      return await _catalogSource.load();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'The catalog of the player cannot be read',
        error: error,
        stackTrace: stackTrace,
      );
      return left(
        PlayerCatalogFailure([
          DesignDataIssue(
            file: 'player_catalog.json',
            path: '',
            reason: 'cannot be read: $error',
          ),
        ]),
      );
    }
  }

  @override
  Future<Either<PlayerArtFailure, SpriteSheet>> loadSheet(
    PlayerLayer layer,
  ) async {
    final String text;
    try {
      text = await _artSource.readSheet(layer);
    } on Object catch (error) {
      return left(_missing(layer, PlayerArtSource.sheetPath(layer), error));
    }
    return _parser.parse(layer.modelId, text).mapLeft((wrong) {
      final failure = PlayerArtFailure(layer, wrong.detail, cause: wrong);
      _logger.error(failure.message);
      return failure;
    });
  }

  @override
  Future<Either<PlayerArtFailure, Uint8List>> loadAtlas(
    PlayerLayer layer,
    String file,
  ) async {
    try {
      return right(await _artSource.readAtlas(file));
    } on Object catch (error) {
      return left(_missing(layer, PlayerArtSource.atlasPath(file), error));
    }
  }

  PlayerArtFailure _missing(PlayerLayer layer, String path, Object error) {
    final failure = PlayerArtFailure(
      layer,
      '$path cannot be read',
      cause: error,
    );
    _logger.error(failure.message, error: error);
    return failure;
  }
}
