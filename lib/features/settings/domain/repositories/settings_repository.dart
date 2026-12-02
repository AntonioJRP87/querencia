import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';

/// Where the game keeps the choices of the player.
abstract interface class SettingsRepository {
  /// The language the player chose, or null if they never chose one (the
  /// language of the device is used then).
  Future<Either<Failure, AppLanguage?>> getLanguage();

  /// Stores the language the player chose.
  Future<Either<Failure, Unit>> saveLanguage(AppLanguage language);
}
