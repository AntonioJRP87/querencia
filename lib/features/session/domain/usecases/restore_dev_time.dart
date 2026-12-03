import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/adjustable_game_clock.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';

/// Dev tool: when the game starts, puts the accelerated time of the last
/// session back on the clock.
///
/// The saved offset can be older than the last played time: the game keeps
/// saving the accelerated time as it runs, but the offset is only saved when
/// the team changes something. So the offset is raised, if it has to be, until
/// the game time is no earlier than the last played time. Otherwise opening
/// the game again at x60 would find a clock that went back.
class RestoreDevTime implements UseCase<Unit, NoParams> {
  /// Creates the use case for the adjustable clock, which runs on top of
  /// the base clock.
  const RestoreDevTime({
    required this._repository,
    required this._clock,
    required this._base,
  });

  final SessionRepository _repository;
  final AdjustableGameClock _clock;
  final GameClock _base;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    final saved = await _repository.getDevTimeState();
    final snapshot = await _repository.getSnapshot();

    final failure =
        saved.getLeft().toNullable() ?? snapshot.getLeft().toNullable();
    if (failure != null) return left(failure);

    final state = saved.getRight().toNullable()!;
    var offset = state.offset;
    final last = snapshot.getRight().toNullable()!.lastPlayedAt;
    if (last != null) {
      final needed = last.difference(_base.now());
      if (needed > offset) offset = needed;
    }

    _clock.restore(speed: state.speed, offset: offset);
    return right(unit);
  }
}
