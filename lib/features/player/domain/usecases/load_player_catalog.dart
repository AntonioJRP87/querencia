import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/repositories/player_repository.dart';

/// Loads the catalog of the player, checked against the index of its art
/// (spec 010, RF-2 and RF-3).
///
/// An invalid catalog is a [PlayerCatalogFailure] with every issue; an empty
/// one is an [EmptyPlayerCatalogFailure]: never a player without options.
/// An error that the repository throws becomes an [UnexpectedFailure].
class LoadPlayerCatalog implements UseCase<PlayerCatalog, NoParams> {
  /// Creates the use case.
  const LoadPlayerCatalog({required this._repository});

  final PlayerRepository _repository;

  @override
  Future<Either<Failure, PlayerCatalog>> call(NoParams params) async {
    try {
      return await _repository.loadCatalog();
    } on Object catch (error) {
      return left(
        UnexpectedFailure('The catalog of the player failed', cause: error),
      );
    }
  }
}
