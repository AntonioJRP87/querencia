import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/guard.dart';
import 'package:querencia/features/camera/data/datasources/camera_rules_source.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/controls/data/datasources/action_rules_source.dart';
import 'package:querencia/features/controls/data/datasources/controls_rules_source.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/repositories/controls_repository.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';

/// [ControlsRepository] that reads the rules that come with the app.
///
/// The sources already say what is wrong with a file as issues of that file.
/// Whatever else could fail while reading (something nobody expected) is also
/// turned into an issue of the file, logged, so that the team sees every
/// problem in the same way and nothing is thrown towards the use cases.
class ControlsRepositoryImpl implements ControlsRepository {
  /// Creates the repository.
  const ControlsRepositoryImpl({
    required this._controlsSource,
    required this._cameraSource,
    required this._actionSource,
    required this._logger,
  });

  final ControlsRulesSource _controlsSource;
  final CameraRulesSource _cameraSource;
  final ActionRulesSource _actionSource;
  final AppLogger _logger;

  @override
  Future<Either<Failure, ControlsRules>> loadControlsRules() =>
      _read(_controlsSource.load, 'controls_rules.json');

  @override
  Future<Either<Failure, CameraRules>> loadCameraRules() =>
      _read(_cameraSource.load, 'camera_rules.json');

  @override
  Future<Either<Failure, ActionRules>> loadActionRules() =>
      _read(_actionSource.load, 'action_rules.json');

  Future<Either<Failure, T>> _read<T>(
    Future<Either<Failure, T>> Function() load,
    String file,
  ) async {
    final read = await guard<Either<Failure, T>>(
      load,
      logger: _logger,
      onError: (error, stackTrace) => DesignDataFailure([
        DesignDataIssue(
          file: file,
          path: '',
          reason: 'cannot be read: $error',
        ),
      ]),
    );
    return read.flatMap((loaded) => loaded);
  }
}
