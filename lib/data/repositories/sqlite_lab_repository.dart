import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/text_utils.dart';
import '../../database/app_database.dart';
import '../../database/seeder.dart';
import '../../domain/entities/entities.dart';
import '../models/entity_json.dart';
import '../seed/seed_data.dart';
import 'memory_lab_repository.dart';

/// Production repository: content and user data live in SQLite; search uses
/// FTS5 when available (with an offline typo-tolerant fallback).
class SqliteLabRepository extends MemoryLabRepository {
  SqliteLabRepository._(
    this._db,
    this._mode, {
    required DataBundle bundle,
    required Set<String> favorites,
    required List<String> history,
    required Map<String, List<String>> recents,
    required Map<String, String> settings,
  }) : super(
          bundle: bundle,
          favorites: favorites,
          history: history,
          recents: recents,
          settings: settings,
          engineName: 'sqlite',
          searchModeName: _mode,
        );

  final Database _db;
  final String _mode;

  static Future<SqliteLabRepository> create(AppDatabase adb) async {
    final db = adb.db;

    Future<List<T>> load<T>(
      String table,
      T Function(Map<String, dynamic>) fromJson,
    ) async {
      final rows = await db.query(table, columns: ['data_json'], orderBy: 'rowid');
      return rows
          .map((r) => fromJson(
                Map<String, dynamic>.from(jsonDecode(r['data_json'] as String) as Map),
              ))
          .toList();
    }

    final tests = await load('laboratory_tests', testFromJson);
    final bundle = DataBundle(
      departments: await load('departments', departmentFromJson),
      tests: tests,
      tubes: await load('collection_tubes', tubeFromJson),
      ranges: await load('reference_ranges', rangeFromJson),
      specimens: await load('specimen_types', specimenFromJson),
      sources: await load('medical_sources', sourceFromJson),
      documents: await load('medical_documents', documentFromJson),
      phlebotomy: await load('collection_instructions', topicFromJson),
    );

    final favRows = await db.query(
      'favorites',
      where: 'kind = ?',
      whereArgs: ['test'],
      orderBy: 'created_at',
    );
    final histRows = await db.query(
      'search_history',
      orderBy: 'searched_at DESC',
      limit: 20,
    );
    final recentRows = await db.query('recently_viewed', orderBy: 'viewed_at DESC');
    final recents = <String, List<String>>{};
    for (final r in recentRows) {
      recents.putIfAbsent(r['kind'] as String, () => <String>[]).add(r['ref_id'] as String);
    }
    final settingRows = await db.query('application_settings');

    return SqliteLabRepository._(
      db,
      adb.searchMode,
      bundle: bundle,
      favorites: favRows.map((r) => r['ref_id'] as String).toSet(),
      history: histRows.map((r) => r['query'] as String).toList(),
      recents: recents,
      settings: {
        for (final r in settingRows) r['key'] as String: r['value'] as String,
      },
    );
  }

  int get _now => DateTime.now().millisecondsSinceEpoch;

  @override
  DatabaseInfo get info {
    final base = super.info;
    return DatabaseInfo(
      engine: 'sqlite',
      schemaVersion: kSchemaVersion,
      searchMode: _mode,
      counts: base.counts,
    );
  }

  /// Fresh table counts straight from SQLite (used by the settings screen).
  Future<Map<String, int>> liveCounts() => countTables(_db);

  @override
  Future<List<SearchResult>> search(String query, {String? kind}) async {
    final tokens = normalizeText(query).split(' ').where((t) => t.isNotEmpty).toList();
    if (tokens.isEmpty) return const [];
    try {
      List<Map<String, Object?>> rows;
      if (_mode == 'fts5') {
        final match = tokens.map((t) => '"${t.replaceAll('"', '')}"*').join(' ');
        rows = await _db.rawQuery(
          'SELECT kind, ref_id FROM search_index WHERE search_index MATCH ? ORDER BY rank LIMIT 80',
          [match],
        );
      } else {
        final where = tokens.map((_) => '(title LIKE ? OR body LIKE ?)').join(' AND ');
        final args = <Object?>[];
        for (final t in tokens) {
          args
            ..add('%$t%')
            ..add('%$t%');
        }
        rows = await _db.rawQuery(
          'SELECT kind, ref_id FROM search_index WHERE $where LIMIT 80',
          args,
        );
      }
      final byKey = {for (final d in searchEngine.docs) d.key: d};
      final out = <SearchResult>[];
      for (final r in rows) {
        final k = r['kind'] as String;
        if (kind != null && k != kind) continue;
        final doc = byKey['$k:${r['ref_id']}'];
        if (doc != null) out.add(doc.toResult());
      }
      if (out.isNotEmpty) return out;
    } catch (_) {
      // FTS query problem: fall through to the in-memory engine.
    }
    return super.search(query, kind: kind);
  }

  @override
  Future<void> addSearchHistory(String query) async {
    await super.addSearchHistory(query);
    final q = query.trim();
    if (q.isEmpty) return;
    try {
      await _db.insert(
        'search_history',
        {'query': q, 'searched_at': _now},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }

  @override
  Future<void> clearSearchHistory() async {
    await super.clearSearchHistory();
    try {
      await _db.delete('search_history');
    } catch (_) {}
  }

  @override
  Future<void> toggleFavorite(String testId) async {
    final wasFavorite = favorites.contains(testId);
    await super.toggleFavorite(testId);
    try {
      if (wasFavorite) {
        await _db.delete(
          'favorites',
          where: 'kind = ? AND ref_id = ?',
          whereArgs: ['test', testId],
        );
      } else {
        await _db.insert(
          'favorites',
          {'kind': 'test', 'ref_id': testId, 'created_at': _now},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    } catch (_) {}
  }

  @override
  Future<void> markViewed(String kind, String id) async {
    await super.markViewed(kind, id);
    try {
      await _db.insert(
        'recently_viewed',
        {'kind': kind, 'ref_id': id, 'viewed_at': _now},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }

  @override
  Future<void> setSetting(String key, String value) async {
    await super.setSetting(key, value);
    try {
      await _db.insert(
        'application_settings',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }
}
