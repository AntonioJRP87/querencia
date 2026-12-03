import 'dart:ui';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/domain/usecases/get_language.dart';
import 'package:querencia/features/settings/domain/usecases/save_language.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

import '../../../../support/fake_app_logger.dart';

class _MockGetLanguage extends Mock implements GetLanguage {}

class _MockSaveLanguage extends Mock implements SaveLanguage {}

void main() {
  late _MockGetLanguage getLanguage;
  late _MockSaveLanguage saveLanguage;
  late FakeAppLogger logger;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(AppLanguage.es);
  });

  setUp(() {
    getLanguage = _MockGetLanguage();
    saveLanguage = _MockSaveLanguage();
    logger = FakeAppLogger();

    when(() => saveLanguage(any())).thenAnswer((_) async => right(unit));
  });

  LocaleBloc bloc({Locale device = const Locale('es')}) => LocaleBloc(
    getLanguage: getLanguage,
    saveLanguage: saveLanguage,
    logger: logger,
    deviceLocale: () => device,
  );

  void givenChoice(AppLanguage? choice) =>
      when(() => getLanguage(any())).thenAnswer((_) async => right(choice));

  LocaleState state(String code, {AppLanguage? choice}) =>
      LocaleState(locale: Locale(code), choice: choice);

  group('the language before anything is read', () {
    test('is Spanish on a Spanish device', () {
      expect(bloc().state, state('es'));
    });

    test('is English on an English device', () {
      expect(bloc(device: const Locale('en')).state, state('en'));
    });

    test('is English on any other device language', () {
      for (final device in [
        const Locale('fr'),
        const Locale('de', 'DE'),
        const Locale('ja'),
      ]) {
        expect(bloc(device: device).state, state('en'), reason: '$device');
      }
    });

    test('ignores the country of the device language', () {
      expect(bloc(device: const Locale('es', 'MX')).state, state('es'));
      expect(bloc(device: const Locale('en', 'GB')).state, state('en'));
    });
  });

  group('LocaleStarted', () {
    blocTest<LocaleBloc, LocaleState>(
      'with no choice saved, the device language stays',
      setUp: () => givenChoice(null),
      build: bloc,
      act: (b) => b.add(const LocaleStarted()),
      expect: () => <LocaleState>[],
      verify: (b) => expect(b.state, state('es')),
    );

    blocTest<LocaleBloc, LocaleState>(
      'with no choice saved and a French device, English stays',
      setUp: () => givenChoice(null),
      build: () => bloc(device: const Locale('fr')),
      act: (b) => b.add(const LocaleStarted()),
      expect: () => <LocaleState>[],
      verify: (b) => expect(b.state, state('en')),
    );

    blocTest<LocaleBloc, LocaleState>(
      'a saved English choice wins over a Spanish device',
      setUp: () => givenChoice(AppLanguage.en),
      build: bloc,
      act: (b) => b.add(const LocaleStarted()),
      expect: () => [state('en', choice: AppLanguage.en)],
    );

    blocTest<LocaleBloc, LocaleState>(
      'a saved Spanish choice wins over an English device',
      setUp: () => givenChoice(AppLanguage.es),
      build: () => bloc(device: const Locale('en')),
      act: (b) => b.add(const LocaleStarted()),
      expect: () => [state('es', choice: AppLanguage.es)],
    );

    blocTest<LocaleBloc, LocaleState>(
      'a saved choice wins over a French device',
      setUp: () => givenChoice(AppLanguage.es),
      build: () => bloc(device: const Locale('fr')),
      act: (b) => b.add(const LocaleStarted()),
      expect: () => [state('es', choice: AppLanguage.es)],
    );

    blocTest<LocaleBloc, LocaleState>(
      'an unreadable choice keeps the device language and is logged',
      setUp: () => when(() => getLanguage(any())).thenAnswer(
        (_) async => left(const StorageFailure('cannot read')),
      ),
      build: bloc,
      act: (b) => b.add(const LocaleStarted()),
      expect: () => <LocaleState>[],
      verify: (b) {
        expect(b.state, state('es'));
        expect(logger.errors, hasLength(1));
      },
    );
  });

  group('LocaleChanged', () {
    blocTest<LocaleBloc, LocaleState>(
      'switches the language and saves the choice',
      build: bloc,
      act: (b) => b.add(const LocaleChanged(AppLanguage.en)),
      expect: () => [state('en', choice: AppLanguage.en)],
      verify: (_) => verify(() => saveLanguage(AppLanguage.en)).called(1),
    );

    blocTest<LocaleBloc, LocaleState>(
      'can switch back and forth, saving each choice',
      build: bloc,
      act: (b) => b
        ..add(const LocaleChanged(AppLanguage.en))
        ..add(const LocaleChanged(AppLanguage.es)),
      expect: () => [
        state('en', choice: AppLanguage.en),
        state('es', choice: AppLanguage.es),
      ],
      verify: (_) {
        verify(() => saveLanguage(AppLanguage.en)).called(1);
        verify(() => saveLanguage(AppLanguage.es)).called(1);
      },
    );

    blocTest<LocaleBloc, LocaleState>(
      'choosing the language the device already uses is still a saved choice',
      build: bloc,
      act: (b) => b.add(const LocaleChanged(AppLanguage.es)),
      expect: () => [state('es', choice: AppLanguage.es)],
      verify: (_) => verify(() => saveLanguage(AppLanguage.es)).called(1),
    );

    blocTest<LocaleBloc, LocaleState>(
      'choosing the language already chosen changes and saves nothing',
      build: bloc,
      seed: () => state('en', choice: AppLanguage.en),
      act: (b) => b.add(const LocaleChanged(AppLanguage.en)),
      expect: () => <LocaleState>[],
      verify: (_) => verifyNever(() => saveLanguage(any())),
    );

    blocTest<LocaleBloc, LocaleState>(
      'an unsaved choice stays switched for the session and is logged',
      setUp: () => when(() => saveLanguage(any())).thenAnswer(
        (_) async => left(const StorageFailure('cannot save')),
      ),
      build: bloc,
      act: (b) => b.add(const LocaleChanged(AppLanguage.en)),
      expect: () => [state('en', choice: AppLanguage.en)],
      verify: (b) {
        expect(b.state, state('en', choice: AppLanguage.en));
        expect(logger.errors, hasLength(1));
      },
    );

    blocTest<LocaleBloc, LocaleState>(
      'logs nothing when the choice is saved',
      build: bloc,
      act: (b) => b.add(const LocaleChanged(AppLanguage.en)),
      verify: (_) => expect(logger.calls, isEmpty),
    );
  });

  group('LocaleState', () {
    test('compares by locale and choice', () {
      expect(state('es'), state('es'));
      expect(state('es'), isNot(state('en')));
      expect(
        state('es'),
        isNot(state('es', choice: AppLanguage.es)),
      );
    });
  });
}
