import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/session/domain/entities/invalid_absence_failure.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';

/// Dev tool: makes the game believe it was last played the given number of
/// days ago, so the next opening catches up with that time.
///
/// It writes the time directly, even though it moves the saved time backwards
/// (which `SaveLastPlayed` never does), so whoever uses it has to stop the
/// autosave until the game is reopened. The limit of the longest absence is
/// applied when the game is opened, not here.
class SimulateAbsence implements UseCase<Unit, int> {
  /// Creates the use case.
  const SimulateAbsence({required this._repository, required this._clock});

  final SessionRepository _repository;
  final GameClock _clock;

  /// Forces the last played time to `days` days before the game time now.
  ///
  /// A number of days below one is an [InvalidAbsenceFailure].
  @override
  Future<Either<Failure, Unit>> call(int days) async {
    if (days < 1) return left(InvalidAbsenceFailure(days));

    return _repository.saveLastPlayedAt(
      _clock.now().subtract(Duration(days: days)),
    );
  }
}
