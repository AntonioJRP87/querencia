import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/animal_art/data/datasources/animal_art_source.dart';
import 'package:querencia/features/animal_art/data/datasources/animal_catalog_source.dart';
import 'package:querencia/features/animal_art/data/models/sprite_sheet_parser.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_failure.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/animal_art/domain/repositories/animal_art_repository.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';

/// [AnimalArtRepository] that reads the art that comes with the app.
///
/// A file that is not there is an [AnimalArtFailure] that names the model and
/// the path; whatever else could fail while reading (something nobody
/// expected) is logged and comes back as an [UnexpectedFailure], so nothing
/// is thrown towards the use cases.
class AnimalArtRepositoryImpl implements AnimalArtRepository {
  /// Creates the repository.
  const AnimalArtRepositoryImpl({
    required this._catalogSource,
    required this._artSource,
    required this._logger,
    this._parser = const SpriteSheetParser(),
  });

  final AnimalCatalogSource _catalogSource;
  final AnimalArtSource _artSource;
  final AppLogger _logger;
  final SpriteSheetParser _parser;

  @override
  Future<Either<Failure, AnimalCatalog>> loadCatalog() async {
    try {
      return await _catalogSource.load();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'The animal catalog cannot be read',
        error: error,
        stackTrace: stackTrace,
      );
      return left(
        DesignDataFailure([
          DesignDataIssue(
            file: 'animal_art.json',
            path: '',
            reason: 'cannot be read: $error',
          ),
        ]),
      );
    }
  }

  @override
  Future<Either<Failure, SpriteSheet>> loadSheet(String model) async {
    final String text;
    try {
      text = await _artSource.readSheet(model);
    } on Object catch (error) {
      return left(_missing(model, AnimalArtSource.sheetPath(model), error));
    }
    return _parser.parse(model, text);
  }

  @override
  Future<Either<Failure, Uint8List>> loadAtlas(
    String model,
    String file,
  ) async {
    try {
      return right(await _artSource.readAtlas(model, file));
    } on Object catch (error) {
      return left(
        _missing(model, AnimalArtSource.atlasPath(model, file), error),
      );
    }
  }

  AnimalArtFailure _missing(String model, String path, Object error) {
    final failure = AnimalArtFailure(
      AnimalArtProblem.missingFile,
      model,
      '$path cannot be read: $error',
    );
    _logger.error(failure.message);
    return failure;
  }
}
