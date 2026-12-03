import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/map/presentation/bloc/map_test_bloc.dart';
import 'package:querencia/features/map/presentation/pages/map_test_route.dart';

class _MockMapTestBloc extends MockBloc<MapTestEvent, MapTestState>
    implements MapTestBloc {}

void main() {
  setUpAll(() => registerFallbackValue(const MapTestOpened('x')));

  testWidgets('creates the bloc and opens the test map with it', (
    tester,
  ) async {
    final bloc = _MockMapTestBloc();
    when(() => bloc.state).thenReturn(const MapTestState.loading());
    var created = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: MapTestRoute(
          create: () {
            created++;
            return bloc;
          },
        ),
      ),
    );
    await tester.pump();

    expect(created, 1);
    verify(() => bloc.add(const MapTestOpened('mapa_prueba.tmx'))).called(1);
    expect(find.text('Loading the map…'), findsOneWidget);
  });

  testWidgets('does not create the bloc again when it rebuilds', (
    tester,
  ) async {
    final bloc = _MockMapTestBloc();
    when(() => bloc.state).thenReturn(const MapTestState.loading());
    var created = 0;
    Widget build() => MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MapTestRoute(
        create: () {
          created++;
          return bloc;
        },
      ),
    );

    await tester.pumpWidget(build());
    await tester.pumpWidget(build());

    expect(created, 1);
  });
}
