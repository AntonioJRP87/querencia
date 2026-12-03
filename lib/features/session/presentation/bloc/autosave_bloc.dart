import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/ticker.dart';
import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_event.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_state.dart';

export 'package:querencia/features/session/presentation/bloc/autosave_event.dart';
export 'package:querencia/features/session/presentation/bloc/autosave_state.dart';

/// Saves when the game was last played, so little is lost if the game stops.
///
/// While the app is in the foreground it saves at every tick of the interval
/// of the time rules (30 seconds). When the app leaves the foreground it saves
/// at once and stops ticking, and when it comes back it ticks again without an
/// extra save. If the game dies without a chance to save, at most one interval
/// of play is lost.
///
/// After an [AutosaveSuspended] event it neither ticks nor saves, whatever
/// happens, until the bloc is created again when the app is reopened.
///
/// All the events are handled one after the other, so two saves never run at
/// the same time: saving reads the stored time and then writes it, and two
/// overlapping saves could make it go back.
class AutosaveBloc extends Bloc<AutosaveEvent, AutosaveState> {
  /// Creates the bloc.
  AutosaveBloc({
    required this._saveLastPlayed,
    required this._ticker,
    required this._clock,
    required this._rules,
    required this._logger,
  }) : super(const AutosaveState()) {
    on<AutosaveEvent>(_onEvent, transformer: _oneAtATime());
  }

  final UseCase<Unit, NoParams> _saveLastPlayed;
  final Ticker _ticker;
  final GameClock _clock;
  final TimeRules _rules;
  final AppLogger _logger;

  bool _suspended = false;

  // Cancelled in _stopTicks, which close() also calls.
  // ignore: cancel_subscriptions
  StreamSubscription<void>? _ticks;

  static EventTransformer<E> _oneAtATime<E>() =>
      (events, mapper) => events.asyncExpand(mapper);

  Future<void> _onEvent(AutosaveEvent event, Emitter<AutosaveState> emit) {
    switch (event) {
      case AutosaveStarted():
        _startTicks();
        return Future.value();
      case AutosaveSuspended():
        _suspended = true;
        return _stopTicks();
      case AutosaveTicked():
        return _suspended ? Future.value() : _save(emit);
      case AppLifecycleChanged(:final state):
        if (state == AppLifecycleState.resumed) {
          _startTicks();
          return Future.value();
        }
        return _suspended ? Future.value() : _stopTicksAndSave(emit);
    }
  }

  void _startTicks() {
    if (_suspended) return;
    _ticks ??= _ticker
        .every(_rules.autosaveInterval)
        .listen((_) => add(const AutosaveTicked()));
  }

  Future<void> _stopTicksAndSave(Emitter<AutosaveState> emit) async {
    await _stopTicks();
    await _save(emit);
  }

  Future<void> _stopTicks() async {
    final ticks = _ticks;
    _ticks = null;
    await ticks?.cancel();
  }

  Future<void> _save(Emitter<AutosaveState> emit) async {
    emit(
      AutosaveState(
        status: AutosaveStatus.saving,
        lastSavedAt: state.lastSavedAt,
      ),
    );

    final result = await _saveLastPlayed(const NoParams());
    result.match(
      (failure) {
        _logger.error(
          'The last played time cannot be saved',
          error: failure.cause ?? failure,
        );
        emit(
          AutosaveState(
            status: AutosaveStatus.failure,
            lastSavedAt: state.lastSavedAt,
          ),
        );
      },
      (_) => emit(
        AutosaveState(
          status: AutosaveStatus.saved,
          lastSavedAt: _clock.now(),
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _stopTicks();
    return super.close();
  }
}
