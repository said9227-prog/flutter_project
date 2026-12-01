import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/failures.dart';
import '../data/seed/seed_data.dart';
import 'migrations.dart';
import 'seeder.dart';

/// Opens, migrates and seeds the local SQLite database.
class AppDatabase {
  AppDatabase._(this.db, this.searchMode);

  static const String fileName = 'al_awni_lab.db';
  static const String schemaAsset = 'assets/database/schema.sql';

  final Database db;

  /// 'fts5' when SQLite FTS5 is available, otherwise 'like'.
  final String searchMode;

  /// Opens the database. Throws [DatabaseFailure] on any error so the caller
  /// can fall back to the in-memory repository.
  static Future<AppDatabase> open({String? path}) async {
    try {
      final schema = await rootBundle.loadString(schemaAsset);
      final dbPath = path ?? p.join(await getDatabasesPath(), fileName);
      final db = await openDatabase(
        dbPath,
        version: kSchemaVersion,
        onConfigure: (d) async {
          await d.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (d, version) async {
          for (final s in splitSqlStatements(schema)) {
            await d.execute(s);
          }
          for (final s in Migrations.statementsFor(1, version)) {
            await d.execute(s);
          }
        },
        onUpgrade: (d, oldVersion, newVersion) async {
          for (final s in Migrations.statementsFor(oldVersion, newVersion)) {
            await d.execute(s);
          }
        },
      );
      final mode = await _ensureSearchIndex(db);
      await DatabaseSeeder(db).seedIfNeeded(SeedData.bundle());
      return AppDatabase._(db, mode);
    } catch (e) {
      throw DatabaseFailure('Unable to open the local database', e);
    }
  }

  /// Creates the FTS5 index when supported, else a plain table used with LIKE.
  static Future<String> _ensureSearchIndex(Database db) async {
    final existing = await db.rawQuery(
      "SELECT sql FROM sqlite_master WHERE name = 'search_index'",
    );
    if (existing.isNotEmpty) {
      final sql = (existing.first['sql'] as String? ?? '').toLowerCase();
      return sql.contains('fts5') ? 'fts5' : 'like';
    }
    try {
      await db.execute(
        "CREATE VIRTUAL TABLE search_index USING fts5(kind UNINDEXED, ref_id UNINDEXED, title, body, tokenize = 'unicode61 remove_diacritics 2')",
      );
      return 'fts5';
    } catch (_) {
      await db.execute(
        'CREATE TABLE IF NOT EXISTS search_index (kind TEXT, ref_id TEXT, title TEXT, body TEXT)',
      );
      return 'like';
    }
  }

  Future<void> close() => db.close();
}
