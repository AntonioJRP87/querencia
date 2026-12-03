import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/guard.dart';
import 'package:querencia/features/design_data/data/datasources/asset_design_data_source.dart';
import 'package:querencia/features/design_data/domain/entities/design_collection.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/design_data/domain/repositories/design_data_repository.dart';

/// [DesignDataRepository] that reads the files bundled with the app.
class DesignDataRepositoryImpl implements DesignDataRepository {
  /// Creates the repository.
  const DesignDataRepositoryImpl({
    required this._source,
    required this._logger,
  });

  final AssetDesignDataSource _source;
  final AppLogger _logger;

  @override
  Future<Either<Failure, Object?>> loadDocument(DesignCollection collection) =>
      _load(
        label: collection.fileName,
        read: () => _source.readData(collection),
        message: 'The design data ${collection.fileName} cannot be read',
      );

  @override
  Future<Either<Failure, Map<String, Object?>>> loadSchema(
    DesignCollection collection,
  ) async {
    final label = 'schemas/${collection.schemaFileName}';
    final loaded = await _load(
      label: label,
      read: () => _source.readSchema(collection),
      message: 'The schema $label cannot be read',
    );
    return loaded.flatMap((json) {
      if (json is Map<String, Object?>) return right(json);
      return left(
        DesignDataFailure([
          DesignDataIssue(
            file: label,
            path: '',
            reason: 'must be a JSON object',
          ),
        ]),
      );
    });
  }

  Future<Either<Failure, Object?>> _load({
    required String label,
    required Future<String> Function() read,
    required String message,
  }) async {
    final text = await guard(
      read,
      logger: _logger,
      onError: (error, stackTrace) => StorageFailure(message, cause: error),
    );
    return text.flatMap((source) {
      try {
        return right(jsonDecode(source));
      } on FormatException catch (error) {
        return left(
          DesignDataFailure([
            DesignDataIssue(
              file: label,
              path: '',
              reason: 'is not valid JSON: ${error.message}',
            ),
          ]),
        );
      }
    });
  }
}
