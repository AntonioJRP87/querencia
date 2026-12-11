import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';

/// Opens the game: works out how much time has passed since it was last
/// played and remembers that it is being played now.
///
/// The last played time never goes back: if the device clock is behind it,
/// nothing is saved.
///
/// Every opening also makes sure the world has its game save, with the seed
/// of its weather (spec 009, RF-19), through [_ensureGameSave]: it is created
/// the first time and only read later. If that fails, it is logged and the
/// opening goes on.
class OpenSession implements UseCase<CatchUp, NoParams> {
  /// Creates the use case.
  const OpenSession({
    required this._repository,
    required this._clock,
    required this._rules,
    this._ensureGameSave,
    this._logger,
  });

  final SessionRepository _repository;
  final GameClock _clock;
  final TimeRules _rules;
  final UseCase<Object?, NoParams>? _ensureGameSave;
  final AppLogger? _logger;

  @override
  Future<Either<Failure, CatchUp>> call(NoParams params) async {
    final ensured = await _ensureGameSave?.call(const NoParams());
    ensured?.match(
      (failure) => _logger?.error(
        'The game save cannot be ensured, the game opens without it: '
        '${failure.message}',
      ),
      (_) {},
    );

    final read = await _repository.getSnapshot();
    return read.match((failure) async => left(failure), (snapshot) async {
      final now = _clock.now();
      final last = snapshot.lastPlayedAt;
      final catchUp = calculateCatchUp(now, last, _rules);

      final isLater = last == null || now.isAfter(last);
      if (!isLater) return right(catchUp);

      final saved = await _repository.saveLastPlayedAt(now);
      return saved.map((_) => catchUp);
    });
  }
}
