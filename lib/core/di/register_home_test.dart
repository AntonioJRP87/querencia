import 'package:get_it/get_it.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/ticker.dart';
import 'package:querencia/features/home_test/presentation/bloc/home_test_bloc.dart';

/// Registers the bloc of the provisional test screen.
void registerHomeTest(GetIt container) {
  container.registerFactory<HomeTestBloc>(
    () => HomeTestBloc(
      clock: container<GameClock>(),
      ticker: container<Ticker>(),
    ),
  );
}
