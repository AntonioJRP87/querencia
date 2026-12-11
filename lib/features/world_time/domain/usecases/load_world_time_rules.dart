import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';

/// The rules of the world, with each wrong part of the file by default
/// (spec 009, RF-43). Every problem of the file is logged with its file and
/// field; it never fails.
class LoadWorldTimeRules implements UseCase<WorldTimeRules, NoParams> {
  /// Creates the use case.
  const LoadWorldTimeRules({required this._repository, required this._logger});

  final WorldTimeRepository _repository;
  final AppLogger _logger;

  @override
  Future<Either<Failure, WorldTimeRules>> call(NoParams params) async {
    final read = await _repository.loadRules();
    for (final issue in read.issues) {
      _logger.error('Wrong design data, its part goes by default: $issue');
    }
    return right(read.rules);
  }
}
