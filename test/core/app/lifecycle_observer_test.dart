import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/app/lifecycle_observer.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';

class _MockAutosaveBloc extends MockBloc<AutosaveEvent, AutosaveState>
    implements AutosaveBloc {}

void main() {
  late _MockAutosaveBloc bloc;

  setUpAll(() => registerFallbackValue(const AutosaveStarted()));

  setUp(() {
    bloc = _MockAutosaveBloc();
    when(() => bloc.state).thenReturn(const AutosaveState());
  });

  Future<void> pumpObserver(WidgetTester tester) => tester.pumpWidget(
    BlocProvider<AutosaveBloc>.value(
      value: bloc,
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: LifecycleObserver(child: Text('the game')),
      ),
    ),
  );

  List<AppLifecycleState> sentStates() => verify(() => bloc.add(captureAny()))
      .captured
      .whereType<AppLifecycleChanged>()
      .map((event) => event.state)
      .toList();

  testWidgets('shows its child', (tester) async {
    await pumpObserver(tester);

    expect(find.text('the game'), findsOneWidget);
  });

  testWidgets('sends nothing before the state of the app changes', (
    tester,
  ) async {
    await pumpObserver(tester);

    verifyNever(() => bloc.add(any()));
  });

  testWidgets('sends the event when the app leaves the foreground', (
    tester,
  ) async {
    await pumpObserver(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);

    expect(sentStates(), [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
  });

  testWidgets('sends the event when the app comes back', (tester) async {
    await pumpObserver(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    expect(sentStates(), [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
  });

  testWidgets('stops sending events when it leaves the tree', (tester) async {
    await pumpObserver(tester);
    await tester.pumpWidget(const SizedBox());

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);

    verifyNever(() => bloc.add(any()));
  });
}
