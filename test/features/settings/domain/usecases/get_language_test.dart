import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/domain/usecases/get_language.dart';

import '../../../../support/mock_settings_repository.dart';

void main() {
  late MockSettingsRepository repository;
  late GetLanguage getLanguage;

  setUp(() {
    repository = MockSettingsRepository();
    getLanguage = GetLanguage(repository);
  });

  for (final language in AppLanguage.values) {
    test('returns the chosen language: ${language.code}', () async {
      when(() => repository.getLanguage()).thenAnswer(
        (_) async => right(language),
      );

      expect(
        await getLanguage(const NoParams()),
        right<Failure, AppLanguage?>(language),
      );
    });
  }

  test('returns no language when the player never chose one', () async {
    when(() => repository.getLanguage()).thenAnswer((_) async => right(null));

    expect(
      await getLanguage(const NoParams()),
      right<Failure, AppLanguage?>(null),
    );
  });

  test('returns the failure when the choice cannot be read', () async {
    const failure = StorageFailure('cannot read');
    when(() => repository.getLanguage()).thenAnswer((_) async => left(failure));

    expect(
      await getLanguage(const NoParams()),
      left<Failure, AppLanguage?>(failure),
    );
  });
}
