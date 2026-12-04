import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_bloc.dart';
import 'package:querencia/features/controls/presentation/pages/controls_test_route.dart';

class _MockControlsTestBloc
    extends MockBloc<ControlsTestEvent, ControlsTestState>
    implements ControlsTestBloc {}

void main() {
  setUpAll(() => registerFallbackValue(const ControlsTestOpened('x')));

  Widget app(ControlsTestBloc Function() create) => MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: ControlsTestRoute(create: create),
  );

  testWidgets('creates the bloc and opens the big map with it', (tester) async {
    final bloc = _MockControlsTestBloc();
    when(() => bloc.state).thenReturn(const ControlsTestState.loading());
    var created = 0;

    await tester.pumpWidget(
      app(() {
        created++;
        return bloc;
      }),
    );
    await tester.pump();

    expect(created, 1);
    verify(
      () => bloc.add(const ControlsTestOpened('mapa_grande.tmx')),
    ).called(1);
    expect(find.text('Loading the map…'), findsOneWidget);
  });

  testWidgets('does not create the bloc again when it rebuilds', (
    tester,
  ) async {
    final bloc = _MockControlsTestBloc();
    when(() => bloc.state).thenReturn(const ControlsTestState.loading());
    var created = 0;
    ControlsTestBloc create() {
      created++;
      return bloc;
    }

    await tester.pumpWidget(app(create));
    await tester.pumpWidget(app(create));

    expect(created, 1);
  });
}
