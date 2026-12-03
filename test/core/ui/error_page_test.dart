import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/core/ui/error_page.dart';

void main() {
  Future<void> pumpPage(
    WidgetTester tester,
    ErrorPage page, {
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: page,
      ),
    );
  }

  testWidgets('shows the title and the message', (tester) async {
    await pumpPage(
      tester,
      const ErrorPage(title: 'Something went wrong', message: 'Try again.'),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Try again.'), findsOneWidget);
  });

  testWidgets('the title uses the title style of the theme', (tester) async {
    await pumpPage(
      tester,
      const ErrorPage(title: 'Title', message: 'Message'),
    );

    final title = tester.widget<Text>(find.text('Title'));
    expect(title.style!.fontSize, 20);
  });

  testWidgets('without details it shows nothing else', (tester) async {
    await pumpPage(
      tester,
      const ErrorPage(title: 'Title', message: 'Message'),
    );

    expect(find.byType(Text), findsNWidgets(2));
  });

  testWidgets('with details it shows one line for each', (tester) async {
    await pumpPage(
      tester,
      const ErrorPage(
        title: 'Title',
        message: 'Message',
        details: ['animals.json · items[0].price · must be a number'],
      ),
    );

    expect(
      find.text('animals.json · items[0].price · must be a number'),
      findsOneWidget,
    );
  });

  testWidgets('long texts do not overflow with the text at 150 %', (
    tester,
  ) async {
    await pumpPage(
      tester,
      ErrorPage(
        title: 'A title that is long enough to need more than one line',
        message: List.filled(8, 'A long message that has to wrap.').join(' '),
        details: List.generate(6, (i) => 'file$i.json · field · reason $i'),
      ),
      textScale: 1.5,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('can be scrolled when it does not fit', (tester) async {
    await pumpPage(
      tester,
      ErrorPage(
        title: 'Title',
        message: 'Message',
        details: List.generate(30, (i) => 'detail $i'),
      ),
    );

    expect(find.byType(Scrollable), findsOneWidget);
    await tester.drag(find.byType(Scrollable), const Offset(0, -300));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
