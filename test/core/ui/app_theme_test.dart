import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/core/ui/app_typography.dart';
import 'package:querencia/core/ui/safe_zone.dart';

void main() {
  final theme = AppTheme.light;

  group('text sizes (GDD 19.0)', () {
    test('titles are 20 sp in a soft serif', () {
      final title = theme.textTheme.titleLarge!;

      expect(title.fontSize, 20);
      expect(title.fontFamily, AppTypography.titleFontFamily);
      expect(title.fontFamilyFallback, contains('serif'));
    });

    test('body text is 14 sp in the platform sans, not the title serif', () {
      expect(theme.textTheme.bodyLarge!.fontSize, 14);
      expect(theme.textTheme.bodyMedium!.fontSize, 14);
      expect(
        theme.textTheme.bodyMedium!.fontFamily,
        isNot(AppTypography.titleFontFamily),
      );
      expect(
        theme.textTheme.bodyMedium!.fontFamilyFallback,
        isNot(contains('serif')),
      );
    });

    test('small text is 12 sp, never smaller', () {
      expect(theme.textTheme.bodySmall!.fontSize, 12);
      expect(theme.textTheme.labelSmall!.fontSize, 12);
    });

    test('button labels are 14 sp', () {
      expect(theme.textTheme.labelLarge!.fontSize, 14);
    });
  });

  group('palette', () {
    test('uses the warm muted palette', () {
      expect(theme.scaffoldBackgroundColor, AppColors.paper);
      expect(theme.colorScheme.primary, AppColors.moss);
      expect(theme.colorScheme.secondary, AppColors.leather);
      expect(theme.colorScheme.error, AppColors.terracotta);
      expect(theme.textTheme.bodyMedium!.color, AppColors.ink);
    });
  });

  group('buttons', () {
    final styles = <String, ButtonStyle?>{
      'filled': theme.filledButtonTheme.style,
      'elevated': theme.elevatedButtonTheme.style,
      'outlined': theme.outlinedButtonTheme.style,
      'text': theme.textButtonTheme.style,
    };

    test('are at least 48 x 48 dp', () {
      styles.forEach((name, style) {
        expect(
          style!.minimumSize!.resolve({}),
          const Size(48, 48),
          reason: name,
        );
      });
      expect(AppSpacing.minTapSize, 48);
    });

    test('keep a full tap target', () {
      expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
    });

    test('have a thin leather border', () {
      final side = theme.outlinedButtonTheme.style!.side!.resolve({});

      expect(side!.width, 1);
      expect(side.color, AppColors.leather);
    });

    test('are separated by 8 dp', () {
      expect(AppSpacing.buttonGap, 8);
    });
  });

  group('safe zone constants (GDD 19.0)', () {
    test('32 dp on the sides and 8 dp above and below', () {
      expect(AppSpacing.safeHorizontal, 32);
      expect(AppSpacing.safeVertical, 8);
    });
  });

  group('rendering', () {
    Future<void> pumpScreen(
      WidgetTester tester, {
      required double textScale,
    }) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(
            body: SafeZone(
              child: Column(
                children: [
                  Text(
                    'A long title that has to wrap to a second line '
                    'when the text is enlarged to one hundred and fifty',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.buttonGap),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () {},
                          child: const Text('A long button label that wraps'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.buttonGap),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {},
                          child: const Text('Another long button label'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('buttons are at least 48 dp tall', (tester) async {
      await pumpScreen(tester, textScale: 1);

      for (final type in [FilledButton, OutlinedButton]) {
        final size = tester.getSize(find.byType(type));
        expect(size.height, greaterThanOrEqualTo(48), reason: '$type');
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('nothing overflows with text at 150 %', (tester) async {
      await pumpScreen(tester, textScale: 1.5);

      expect(tester.takeException(), isNull);
    });

    testWidgets('buttons are separated by 8 dp', (tester) async {
      await pumpScreen(tester, textScale: 1);

      final first = tester.getTopRight(find.byType(FilledButton));
      final second = tester.getTopLeft(find.byType(OutlinedButton));

      expect(second.dx - first.dx, AppSpacing.buttonGap);
    });
  });
}
