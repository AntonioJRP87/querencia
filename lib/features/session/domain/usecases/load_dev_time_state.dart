import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/session/domain/entities/dev_time_state.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';

/// Dev tool: reads the accelerated time kept from the last session (normal
/// time if there is none).
class LoadDevTimeState implements UseCase<DevTimeState, NoParams> {
  /// Creates the use case.
  const LoadDevTimeState(this._repository);

  final SessionRepository _repository;

  @override
  Future<Either<Failure, DevTimeState>> call(NoParams params) =>
      _repository.getDevTimeState();
}
