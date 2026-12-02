import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/domain/repositories/settings_repository.dart';

/// Remembers the language the player chose.
class SaveLanguage implements UseCase<Unit, AppLanguage> {
  /// Creates the use case.
  const SaveLanguage(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AppLanguage params) =>
      _repository.saveLanguage(params);
}
