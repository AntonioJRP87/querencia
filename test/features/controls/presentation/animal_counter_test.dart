import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/features/controls/presentation/widgets/animal_counter.dart';
import 'package:querencia/game/measure/scene_stats.dart';

void main() {
  const stats = SceneStats(
    visible: 7,
    total: 11,
    fps: 59.6,
    frameMillis: 16.78,
    textureBytes: 5 * 1024 * 1024 + 512 * 1024,
  );

  late ValueNotifier<SceneStats> notifier;
  late List<int> asked;

  setUp(() {
    notifier = ValueNotifier(stats);
    asked = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    int hens = 10,
    int maxHens = 29,
    String locale = 'es',
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: AnimalCounter(
              stats: notifier,
              hens: hens,
              maxHens: maxHens,
              onHensChanged: asked.add,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the animals, the frames and the memory (es)', (
    tester,
  ) async {
    await pump(tester);

    expect(
      find.text('7/11 animales · 60 fps · 16.8 ms · 5.5 MB'),
      findsOneWidget,
    );
  });

  testWidgets('shows them in English too', (tester) async {
    await pump(tester, locale: 'en');

    expect(
      find.text('7/11 animals · 60 fps · 16.8 ms · 5.5 MB'),
      findsOneWidget,
    );
  });

  testWidgets('follows what the game says', (tester) async {
    await pump(tester);

    notifier.value = const SceneStats(
      visible: 2,
      total: 3,
      fps: 30,
      frameMillis: 33.3,
      textureBytes: 1024 * 1024,
    );
    await tester.pump();

    expect(
      find.text('2/3 animales · 30 fps · 33.3 ms · 1.0 MB'),
      findsOneWidget,
    );
  });

  testWidgets('asks for one hen more or fewer', (tester) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Más gallinas'));
    await tester.tap(find.byTooltip('Menos gallinas'));

    expect(asked, [11, 9]);
  });

  testWidgets('cannot go below none or above the most', (tester) async {
    await pump(tester, hens: 0);
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.remove))
          .onPressed,
      isNull,
    );

    await pump(tester, hens: 29);
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add))
          .onPressed,
      isNull,
    );
  });

  testWidgets('can be hidden and shown again', (tester) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Ocultar datos'));
    await tester.pump();

    expect(find.textContaining('animales'), findsNothing);
    expect(find.byTooltip('Más gallinas'), findsNothing);

    await tester.tap(find.byTooltip('Mostrar datos'));
    await tester.pump();

    expect(find.textContaining('animales'), findsOneWidget);
  });

  for (final locale in ['es', 'en']) {
    testWidgets('does not overflow at 150 % ($locale)', (tester) async {
      await pump(tester, locale: locale, textScale: 1.5);

      expect(tester.takeException(), isNull);
    });
  }
}
