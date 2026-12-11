import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';

/// Stores the hemisphere chosen: automatic, north or south (spec 009,
/// RF-4).
class SaveHemispherePreference implements UseCase<Unit, HemispherePreference> {
  /// Creates the use case.
  const SaveHemispherePreference({required this._repository});

  final WorldTimeRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(HemispherePreference params) =>
      _repository.saveHemispherePreference(params);
}
