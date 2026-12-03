import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Unit;
import 'package:querencia/core/app/startup/startup_event.dart';
import 'package:querencia/core/app/startup/startup_state.dart';
import 'package:querencia/core/database/database_opener.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

export 'package:querencia/core/app/startup/startup_event.dart';
export 'package:querencia/core/app/startup/startup_state.dart';

/// Starts the game: opens the local database, runs the steps of the flavor,
/// checks the design data and then opens the session.
///
/// If the database cannot be opened the game does not go on and the file is
/// left exactly as it was: the bloc only reports the failure, so the screen
/// can tell the player and offer nothing that touches their data. Design
/// data that does not follow its schema also stops the game: the bloc logs
/// every issue and reports the failure, so the screen shows the details in
/// dev and a generic message in prod.
class StartupBloc extends Bloc<StartupEvent, StartupState> {
  /// Creates the bloc.
  ///
  /// `createOpenSession` is called only once the database is open, because
  /// the session depends on it.
  StartupBloc({
    required this._databaseOpener,
    required this._validateDesignData,
    required this._logger,
    required this._createOpenSession,
    this._afterDatabaseOpen = const [],
  }) : super(const StartupInProgress()) {
    on<StartupRequested>(_onRequested);
  }

  final DatabaseOpener _databaseOpener;
  final List<Future<void> Function()> _afterDatabaseOpen;
  final UseCase<Unit, NoParams> _validateDesignData;
  final AppLogger _logger;
  final UseCase<CatchUp, NoParams> Function() _createOpenSession;

  Future<void> _onRequested(
    StartupRequested event,
    Emitter<StartupState> emit,
  ) async {
    if (state is! StartupInProgress) emit(const StartupInProgress());

    final opened = await _databaseOpener.open();
    final failure = opened.match((failure) => failure, (_) => null);
    if (failure != null) {
      emit(StartupFailed(failure));
      return;
    }

    // Steps of the flavor (the dev tools restore the accelerated time) that
    // must run before anything reads the game time. They never stop the game.
    for (final step in _afterDatabaseOpen) {
      try {
        await step();
      } on Object catch (error, stackTrace) {
        _logger.error(
          'A startup step of the flavor failed',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    final design = await _validateDesignData(const NoParams());
    final invalid = design.match((failure) => failure, (_) => null);
    if (invalid != null) {
      // Other failures were logged where they happened; this one is only
      // known here, with all its issues.
      if (invalid is DesignDataFailure) {
        _logger.error(invalid.message, error: invalid);
      }
      emit(StartupFailed(invalid));
      return;
    }

    final session = await _createOpenSession()(const NoParams());
    emit(
      session.match(StartupFailed.new, StartupReady.new),
    );
  }
}
