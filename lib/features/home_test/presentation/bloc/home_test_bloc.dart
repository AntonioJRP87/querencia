import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/ticker.dart';
import 'package:querencia/features/home_test/presentation/bloc/home_test_event.dart';
import 'package:querencia/features/home_test/presentation/bloc/home_test_state.dart';

export 'package:querencia/features/home_test/presentation/bloc/home_test_event.dart';
export 'package:querencia/features/home_test/presentation/bloc/home_test_state.dart';

/// Feeds the test screen: what was recovered when the game started and the
/// game time, read again every second.
///
/// It has no game rules; it only reads the clock and passes along what the
/// startup worked out.
class HomeTestBloc extends Bloc<HomeTestEvent, HomeTestState> {
  /// Creates the bloc, starting at the current game time.
  HomeTestBloc({required GameClock clock, required this._ticker})
    : _clock = clock,
      super(HomeTestState(now: clock.now())) {
    on<HomeTestStarted>(_onStarted);
    on<HomeTestTicked>(_onTicked);
  }

  final GameClock _clock;
  final Ticker _ticker;

  StreamSubscription<void>? _ticks;

  void _onStarted(HomeTestStarted event, Emitter<HomeTestState> emit) {
    _ticks ??= _ticker
        .every(const Duration(seconds: 1))
        .listen((_) => add(const HomeTestTicked()));

    final catchUp = event.catchUp;
    emit(
      HomeTestState(
        now: _clock.now(),
        previousLastPlayedAt: catchUp.previousLastPlayedAt,
        steps: catchUp.steps,
        wasCapped: catchUp.wasCapped,
        clockWentBack: catchUp.clockWentBack,
      ),
    );
  }

  void _onTicked(HomeTestTicked event, Emitter<HomeTestState> emit) {
    final now = _clock.now();
    if (now != state.now) emit(state.copyWith(now: now));
  }

  @override
  Future<void> close() async {
    await _ticks?.cancel();
    _ticks = null;
    return super.close();
  }
}
