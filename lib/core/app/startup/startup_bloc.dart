import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/app/startup/startup_event.dart';
import 'package:querencia/core/app/startup/startup_state.dart';
import 'package:querencia/core/database/database_opener.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/catch_up.dart';

export 'package:querencia/core/app/startup/startup_event.dart';
export 'package:querencia/core/app/startup/startup_state.dart';

/// Starts the game: opens the local database and then the session.
///
/// If the database cannot be opened the game does not go on and the file is
/// left exactly as it was: the bloc only reports the failure, so the screen
/// can tell the player and offer nothing that touches their data.
class StartupBloc extends Bloc<StartupEvent, StartupState> {
  /// Creates the bloc.
  ///
  /// `createOpenSession` is called only once the database is open, because
  /// the session depends on it.
  StartupBloc({
    required this._databaseOpener,
    required this._createOpenSession,
  }) : super(const StartupInProgress()) {
    on<StartupRequested>(_onRequested);
  }

  final DatabaseOpener _databaseOpener;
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

    final session = await _createOpenSession()(const NoParams());
    emit(
      session.match(StartupFailed.new, StartupReady.new),
    );
  }
}
