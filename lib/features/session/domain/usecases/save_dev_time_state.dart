import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/session/domain/entities/dev_time_state.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';

/// Dev tool: keeps the accelerated time for the next session.
class SaveDevTimeState implements UseCase<Unit, DevTimeState> {
  /// Creates the use case.
  const SaveDevTimeState(this._repository);

  final SessionRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(DevTimeState params) =>
      _repository.saveDevTimeState(params);
}
