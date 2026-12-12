import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_bloc.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_state.dart';
import 'package:querencia/features/controls/presentation/widgets/measurement_panel.dart';
import 'package:querencia/game/measure/frame_probe.dart';
import 'package:querencia/game/measure/frame_samples.dart';
import 'package:querencia/game/world_time/measure_light.dart';

import '../../../support/fake_app_logger.dart';

class _Clock implements MeasureClock {
  @override
  int get micros => 0;
}

void main() {
  late FrameProbe probe;
  late MeasurementBloc bloc;

  Future<void> pump(WidgetTester tester, {String locale = 'es'}) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Made inside the test, so that its streams run in the test's zone.
    probe = FrameProbe(clock: _Clock());
    bloc = MeasurementBloc(probe: probe, logger: FakeAppLogger());
    addTearDown(() async {
      await bloc.close();
      await probe.dispose();
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider.value(
            value: bloc,
            child: const MeasurementPanel(),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the four scenes and the button to measure', (
    tester,
  ) async {
    await pump(tester);

    for (final n in ['1', '10', '20', '30']) {
      expect(find.text(n), findsOneWidget);
    }
    expect(find.text('Medir'), findsOneWidget);
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '30')).selected,
      isTrue,
    );
  });

  testWidgets('choosing a scene selects it', (tester) async {
    await pump(tester);

    await tester.tap(find.text('10'));
    await tester.pump();

    expect(bloc.state.animals, 10);
  });

  testWidgets('shows the two lights of the measure, none chosen (spec 009, '
      'RNF-1)', (tester) async {
    await pump(tester);

    for (final text in ['Sin capa', 'Tormenta noche']) {
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, text))
            .selected,
        isFalse,
      );
    }
  });

  testWidgets('in English too', (tester) async {
    await pump(tester, locale: 'en');
    expect(find.text('No layer'), findsOneWidget);
    expect(find.text('Storm night'), findsOneWidget);
  });

  testWidgets('choosing a light selects it, and choosing it again takes it '
      'away', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Tormenta noche'));
    await tester.pump();
    expect(bloc.state.light, MeasureLight.stormNight);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Tormenta noche'))
          .selected,
      isTrue,
    );

    await tester.tap(find.text('Sin capa'));
    await tester.pump();
    expect(bloc.state.light, MeasureLight.off);

    await tester.tap(find.text('Sin capa'));
    await tester.pump();
    expect(bloc.state.light, isNull);
  });

  testWidgets('measuring shows the phase and the button cancels', (
    tester,
  ) async {
    await pump(tester, locale: 'en');

    await tester.tap(find.text('Measure'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Warming up 1/3 · 5 s'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump();

    expect(bloc.state, const MeasurementState.idle(animals: 30));
    expect(find.text('Measure'), findsOneWidget);
  });

  testWidgets('the scenes cannot be changed while it measures', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Medir'));
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('1'));
    await tester.pump();

    expect(bloc.state.animals, 30);
  });

  testWidgets('says what it came to when it is done', (tester) async {
    await pump(tester);
    const summary = MetricSummary(count: 10, mean: 2.04, p95: 3, max: 4);
    const done = MeasurementState.done(
      animals: 30,
      report: ProbeReport(
        animals: 30,
        runs: [],
        logic: summary,
        draw: MetricSummary(count: 10, mean: 3.46, p95: 4, max: 5),
        raster: summary,
        frame: MetricSummary(count: 10, mean: 9, p95: 12.34, max: 20),
      ),
    );

    bloc.emit(done);
    await tester.pump();

    expect(
      find.text(
        '30 animales · lógica 2.0 ms · dibujo 3.5 ms · fotograma p95 12.3 ms',
      ),
      findsOneWidget,
    );
  });
}
