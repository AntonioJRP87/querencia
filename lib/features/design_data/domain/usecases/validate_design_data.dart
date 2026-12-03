import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/design_data/domain/entities/design_collection.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/design_data/domain/repositories/design_data_repository.dart';
import 'package:querencia/features/design_data/domain/validation/schema_validator.dart';

/// Checks every design data file against its schema.
///
/// Returns `Right(unit)` if all of them follow it, or a [DesignDataFailure]
/// with **all** the issues of all the files. A file that cannot be read at
/// all (a [StorageFailure]) stops the check and is returned as it is.
class ValidateDesignData implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const ValidateDesignData(
    this._repository, {
    this._validator = const SchemaValidator(),
  });

  final DesignDataRepository _repository;
  final SchemaValidator _validator;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    final issues = <DesignDataIssue>[];
    for (final collection in DesignCollection.values) {
      final document = await _repository.loadDocument(collection);
      final schema = await _repository.loadSchema(collection);

      final unreadable =
          _collectProblems(document, issues) ??
          _collectProblems(schema, issues);
      if (unreadable != null) return left(unreadable);

      final loadedDocument = document.toNullable();
      final loadedSchema = schema.toNullable();
      if (loadedSchema != null && document.isRight()) {
        issues.addAll(
          _validator.validate(
            file: collection.fileName,
            document: loadedDocument,
            schema: loadedSchema,
          ),
        );
      }
    }
    return issues.isEmpty ? right(unit) : left(DesignDataFailure(issues));
  }

  /// Adds the issues of a design data failure to [issues] and returns `null`;
  /// returns any other failure, which stops the validation.
  Failure? _collectProblems<T>(
    Either<Failure, T> loaded,
    List<DesignDataIssue> issues,
  ) {
    final failure = loaded.getLeft().toNullable();
    if (failure == null) return null;
    if (failure is DesignDataFailure) {
      issues.addAll(failure.issues);
      return null;
    }
    return failure;
  }
}
