import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';

void main() {
  const one = DesignDataIssue(
    file: 'animals.json',
    path: 'items[0].price',
    reason: 'is required',
  );
  const two = DesignDataIssue(
    file: 'crops.json',
    path: 'schemaVersion',
    reason: 'must be at least 1 but is 0',
  );

  test('is a failure that keeps every issue', () {
    const failure = DesignDataFailure([one, two]);

    expect(failure, isA<Failure>());
    expect(failure.issues, [one, two]);
  });

  test('the message says how many issues there are and lists them', () {
    const failure = DesignDataFailure([one, two]);

    expect(failure.message, contains('2'));
    expect(failure.message, contains('animals.json'));
    expect(failure.message, contains('items[0].price'));
    expect(failure.message, contains('crops.json'));
    expect(failure.message, contains('must be at least 1 but is 0'));
  });

  test('compares by its issues', () {
    expect(const DesignDataFailure([one]), const DesignDataFailure([one]));
    expect(
      const DesignDataFailure([one]),
      isNot(const DesignDataFailure([two])),
    );
  });
}
