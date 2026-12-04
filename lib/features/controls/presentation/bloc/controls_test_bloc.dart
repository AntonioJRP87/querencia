import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/services/joystick_model.dart';
import 'package:querencia/features/controls/domain/usecases/load_controls_setup.dart';
import 'package:querencia/features/controls/domain/usecases/validate_action_texts.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_event.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_state.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

export 'package:querencia/features/controls/presentation/bloc/controls_test_event.dart';
export 'package:querencia/features/controls/presentation/bloc/controls_test_state.dart';

/// Loads the big test map and the rules for the game of the controls, tells
/// the screen how it went and keeps the side of the joystick.
///
/// If something is not valid, every issue is written to the log (not only the
/// first one), so the whole list can be fixed at once. The side of the
/// joystick is only kept in memory while the screen is open: it is a tool of
/// the dev flavor until the settings exist.
class ControlsTestBloc extends Bloc<ControlsTestEvent, ControlsTestState> {
  /// Creates the bloc.
  ControlsTestBloc({
    required this._loadSetup,
    required this._validateTexts,
    required this._logger,
  }) : super(const ControlsTestState.loading()) {
    on<ControlsTestOpened>(_onOpened);
    on<JoystickSideChanged>(_onSideChanged);
  }

  final LoadControlsSetup _loadSetup;
  final ValidateActionTexts _validateTexts;
  final AppLogger _logger;

  JoystickSide _side = JoystickModel.defaultSide;

  Future<void> _onOpened(
    ControlsTestOpened event,
    Emitter<ControlsTestState> emit,
  ) async {
    // A bloc always emits its first state, even if it is the initial one.
    if (state is! ControlsTestLoading) emit(const ControlsTestState.loading());

    final result = await _loadSetup(
      LoadControlsSetupParams(fileName: event.fileName),
    );
    // The texts of the button are checked once the rules are known: a text
    // that does not fit is a configuration error, like a bad rule.
    final checked = await result.match<Future<Either<Failure, ControlsSetup>>>(
      (failure) async => left(failure),
      (setup) async => (await _validateTexts(setup.action)).map((_) => setup),
    );
    checked.match(
      (failure) {
        if (failure is DesignDataFailure) {
          for (final issue in failure.issues) {
            _logger.error('Controls test issue: $issue');
          }
        } else {
          _logger.error(failure.message, error: failure.cause);
        }
        emit(ControlsTestState.failed(failure));
      },
      (setup) => emit(ControlsTestState.ready(setup, _side)),
    );
  }

  void _onSideChanged(
    JoystickSideChanged event,
    Emitter<ControlsTestState> emit,
  ) {
    _side = event.side;
    final current = state;
    // Nothing to give a new side to until the game is ready; it will have it.
    if (current is ControlsTestReady) {
      emit(ControlsTestState.ready(current.setup, _side));
    }
  }
}
