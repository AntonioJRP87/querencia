import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';

/// Saves the current time as the last time the game was played.
///
/// It never moves the saved time backwards: a device clock that is behind (or
/// at the same instant) changes nothing.
class SaveLastPlayed implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const SaveLastPlayed({required this._repository, required this._clock});

  final SessionRepository _repository;
  final GameClock _clock;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    final read = await _repository.getSnapshot();
    return read.match((failure) async => left(failure), (snapshot) async {
      final now = _clock.now();
      final last = snapshot.lastPlayedAt;
      if (last != null && !now.isAfter(last)) return right(unit);

      return _repository.saveLastPlayedAt(now);
    });
  }
}
