import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/domain/usecases/save_language.dart';

import '../../../../support/mock_settings_repository.dart';

void main() {
  late MockSettingsRepository repository;
  late SaveLanguage saveLanguage;

  setUp(() {
    repository = MockSettingsRepository();
    saveLanguage = SaveLanguage(repository);
  });

  for (final language in AppLanguage.values) {
    test('saves the chosen language: ${language.code}', () async {
      when(() => repository.saveLanguage(language)).thenAnswer(
        (_) async => right(unit),
      );

      expect(await saveLanguage(language), right<Failure, Unit>(unit));
      verify(() => repository.saveLanguage(language)).called(1);
    });
  }

  test('returns the failure when the choice cannot be saved', () async {
    const failure = StorageFailure('cannot save');
    when(() => repository.saveLanguage(AppLanguage.es)).thenAnswer(
      (_) async => left(failure),
    );

    expect(
      await saveLanguage(AppLanguage.es),
      left<Failure, Unit>(failure),
    );
  });
}
