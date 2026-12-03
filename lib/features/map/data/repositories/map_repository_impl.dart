import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/guard.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/data/datasources/asset_map_source.dart';
import 'package:querencia/features/map/data/datasources/map_document_parser.dart';
import 'package:querencia/features/map/data/datasources/map_rules_source.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/repositories/map_repository.dart';

/// [MapRepository] that reads the maps and the rules that come with the app.
///
/// A map that is not there, or that cannot be read, is an issue of its file,
/// like a map that is not valid TMX: both are shown to the team in the same
/// way.
class MapRepositoryImpl implements MapRepository {
  /// Creates the repository.
  const MapRepositoryImpl({
    required this._rulesSource,
    required this._mapSource,
    required this._parser,
    required this._logger,
  });

  final MapRulesSource _rulesSource;
  final AssetMapSource _mapSource;
  final MapDocumentParser _parser;
  final AppLogger _logger;

  @override
  Future<Either<Failure, MapRules>> loadRules() => _rulesSource.load();

  @override
  Future<Either<Failure, MapDocument>> loadDocument(String fileName) async {
    final read = await guard<Either<Failure, MapDocument>>(
      () async {
        final files = await _mapSource.read(fileName);
        return _parser.parse(
          fileName: fileName,
          contents: files.contents,
          imageExists: files.imageExists,
        );
      },
      logger: _logger,
      onError: (error, stackTrace) => DesignDataFailure([
        DesignDataIssue(
          file: fileName,
          path: '',
          reason: 'cannot be read: $error',
        ),
      ]),
    );
    return read.flatMap((parsed) => parsed);
  }
}
