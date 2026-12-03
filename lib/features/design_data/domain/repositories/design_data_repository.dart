import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_collection.dart';

/// Gives access to the design data files and their schemas.
abstract interface class DesignDataRepository {
  /// Reads and decodes the data file of [collection].
  ///
  /// A file that is not valid JSON is a `DesignDataFailure` with an issue for
  /// that file; one that cannot be read is a `StorageFailure`.
  Future<Either<Failure, Object?>> loadDocument(DesignCollection collection);

  /// Reads and decodes the schema of [collection], with the same failures as
  /// [loadDocument] (a schema that is not a JSON object is an issue too).
  Future<Either<Failure, Map<String, Object?>>> loadSchema(
    DesignCollection collection,
  );
}
