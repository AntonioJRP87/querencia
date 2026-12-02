import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/domain/repositories/settings_repository.dart';

/// The language the player chose, or null if they never chose one.
class GetLanguage implements UseCase<AppLanguage?, NoParams> {
  /// Creates the use case.
  const GetLanguage(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Either<Failure, AppLanguage?>> call(NoParams params) =>
      _repository.getLanguage();
}
