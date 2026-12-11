import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/repositories/device_sources.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';

/// The game save, created the first time with a new seed and the time of
/// the clock (spec 009, RF-19). Later it is only read, never changed.
class EnsureGameSave implements UseCase<GameSave, NoParams> {
  /// Creates the use case.
  const EnsureGameSave({
    required this._repository,
    required this._clock,
    required this._seeds,
  });

  final WorldTimeRepository _repository;
  final GameClock _clock;
  final SeedSource _seeds;

  @override
  Future<Either<Failure, GameSave>> call(NoParams params) async {
    final read = await _repository.getGameSave();
    return read.match((failure) async => left(failure), (save) async {
      if (save != null) return right(save);
      return _repository.createGameSave(
        GameSave(seed: _seeds.nextSeed(), createdAt: _clock.now()),
      );
    });
  }
}
