import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Minimal user of a query executor, so SQLite can be opened without any
/// generated database class.
class _User implements QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

/// SQLite must work under `flutter test`, on this machine and in the CI, or no
/// repository test of the project can run.
void main() {
  test('opens an in-memory SQLite database and runs a query', () async {
    final executor = NativeDatabase.memory();
    addTearDown(executor.close);

    await executor.ensureOpen(_User());
    final rows = await executor.runSelect('select 1 as one', []);

    expect(rows.single['one'], 1);
  });

  test('stores and reads back a row', () async {
    final executor = NativeDatabase.memory();
    addTearDown(executor.close);
    await executor.ensureOpen(_User());

    await executor.runCustom('create table notes (id integer, body text)');
    await executor.runInsert('insert into notes values (?, ?)', [1, 'hello']);
    final rows = await executor.runSelect('select body from notes', []);

    expect(rows.single['body'], 'hello');
  });
}
