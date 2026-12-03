import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Unit;
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/adjustable_game_clock.dart';
import 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_event.dart';
import 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_state.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

export 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_event.dart';
export 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_state.dart';

/// The tools of the team, only in the dev flavor: faster game time, jumps of
/// days, a simulated absence and a language switch.
///
/// Every action that fails is logged and shown as a failure; none of them
/// throws.
class DebugMenuBloc extends Bloc<DebugMenuEvent, DebugMenuState> {
  /// Creates the bloc.
  ///
  /// The clock is the game clock of the dev flavor; the use case moves the
  /// last played time back, the autosave bloc is told to stop saving so that
  /// nothing overwrites that time, and the locale bloc changes the language.
  DebugMenuBloc({
    required this._clock,
    required this._simulateAbsence,
    required this._autosaveBloc,
    required this._localeBloc,
    required this._logger,
  }) : super(DebugMenuState(speed: _clock.speed)) {
    on<DebugSpeedSelected>(_onSpeedSelected);
    on<DebugDaysSkipped>(_onDaysSkipped);
    on<DebugAbsenceSimulated>(_onAbsenceSimulated);
    on<DebugLanguageSelected>(_onLanguageSelected);
  }

  final AdjustableGameClock _clock;
  final UseCase<Unit, int> _simulateAbsence;
  final AutosaveBloc _autosaveBloc;
  final LocaleBloc _localeBloc;
  final AppLogger _logger;

  void _onSpeedSelected(
    DebugSpeedSelected event,
    Emitter<DebugMenuState> emit,
  ) {
    if (!AdjustableGameClock.speeds.contains(event.speed)) {
      _fail('The speed ${event.speed} cannot be set', emit);
      return;
    }
    _clock.setSpeed(event.speed);
    emit(state.copyWith(speed: _clock.speed, failed: false));
  }

  void _onDaysSkipped(DebugDaysSkipped event, Emitter<DebugMenuState> emit) {
    if (event.days < 1) {
      _fail('${event.days} days cannot be skipped', emit);
      return;
    }
    _clock.skipDays(event.days);
    // Nothing changes on the screen, except that a failure is over.
    if (state.failed) emit(state.copyWith(failed: false));
  }

  Future<void> _onAbsenceSimulated(
    DebugAbsenceSimulated event,
    Emitter<DebugMenuState> emit,
  ) async {
    // First stop the autosave: it would write the current time over the one
    // that is about to be moved back.
    _autosaveBloc.add(const AutosaveSuspended());
    final result = await _simulateAbsence(event.days);
    result.match(
      (failure) {
        _logger.error(failure.message, error: failure.cause ?? failure);
        emit(state.copyWith(failed: true));
      },
      (_) {
        // The absence was written from the game time of now, which includes
        // what the accelerated time has advanced since it was last saved.
        // Save that too, or reopening would lose it and the absence with it.
        _clock.reportState();
        emit(state.copyWith(absenceSimulated: true, failed: false));
      },
    );
  }

  void _onLanguageSelected(
    DebugLanguageSelected event,
    Emitter<DebugMenuState> emit,
  ) {
    _localeBloc.add(LocaleChanged(event.language));
  }

  void _fail(String message, Emitter<DebugMenuState> emit) {
    _logger.error(message);
    emit(state.copyWith(failed: true));
  }
}
