import 'dart:io';

import 'package:al_awni_lab/core/constants/app_constants.dart';
import 'package:al_awni_lab/database/migrations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Static checks of the SQLite schema, indexes and migrations.
/// (Executing the schema against a real SQLite engine happens on a device or
/// emulator; these tests validate the SQL script and migration plan.)
void main() {
  final schema = File('assets/database/schema.sql').readAsStringSync();
  final statements = splitSqlStatements(schema);

  test('schema defines every required table', () {
    for (final table in kRequiredTables) {
      expect(
        statements.any((s) => s.startsWith('CREATE TABLE IF NOT EXISTS $table (')),
        isTrue,
        reason: 'missing table $table',
      );
    }
    expect(kRequiredTables.length, 18);
  });

  test('schema has foreign keys, constraints and indexes', () {
    expect(RegExp('REFERENCES').allMatches(schema).length, greaterThanOrEqualTo(10));
    expect(schema, contains('ON DELETE CASCADE'));
    expect(schema, contains('CHECK ('));
    expect(statements.where((s) => s.startsWith('CREATE INDEX')).length, greaterThanOrEqualTo(10));
  });

  test('statement splitter ignores comments and blank statements', () {
    final parts = splitSqlStatements('-- a comment; with semicolon\nCREATE TABLE a (x INTEGER);\n\nCREATE TABLE b (y TEXT);\n');
    expect(parts, ['CREATE TABLE a (x INTEGER)', 'CREATE TABLE b (y TEXT)']);
    // Every statement of the real schema is a CREATE statement.
    expect(statements.every((s) => s.startsWith('CREATE ')), isTrue);
  });

  test('FTS5 index is created in code with a LIKE fallback', () {
    final source = File('lib/database/app_database.dart').readAsStringSync();
    expect(source, contains('USING fts5'));
    expect(source, contains("return 'like'"));
  });

  group('migrations', () {
    test('current schema version has a migration plan', () {
      expect(kSchemaVersion, 2);
      expect(Migrations.statementsFor(1, kSchemaVersion), isNotEmpty);
      expect(Migrations.statementsFor(kSchemaVersion, kSchemaVersion), isEmpty);
    });

    test('upgrade path applies each step exactly once', () {
      final all = Migrations.statementsFor(0, kSchemaVersion);
      final step2 = Migrations.statementsFor(1, 2);
      expect(all.length, step2.length);
      for (final s in all) {
        expect(s.startsWith('CREATE INDEX IF NOT EXISTS'), isTrue);
      }
    });

    test('migration statements reference tables that exist in the schema', () {
      for (final s in Migrations.statementsFor(1, kSchemaVersion)) {
        final table = RegExp(r' ON (\w+) ').firstMatch(s)!.group(1)!;
        expect(kRequiredTables, contains(table));
      }
    });
  });
}
