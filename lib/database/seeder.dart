import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/bi.dart';
import '../data/models/entity_json.dart';
import '../data/seed/seed_data.dart';
import '../domain/usecases/calculators.dart';
import '../domain/usecases/search_engine.dart';

/// Writes the bundled content into SQLite (idempotent, versioned).
class DatabaseSeeder {
  DatabaseSeeder(this.db);

  final Database db;

  static const List<String> _clearOrder = [
    'tube_test_relations',
    'test_synonyms',
    'reference_ranges',
    'laboratory_tests',
    'specimen_handling',
    'collection_instructions',
    'medical_documents',
    'calculators',
    'methodologies',
    'collection_tubes',
    'tube_additives',
    'specimen_types',
    'departments',
    'medical_sources',
    'search_index',
  ];

  /// Seeds the database when it is empty or the seed version changed.
  /// Returns true when content was (re)written.
  Future<bool> seedIfNeeded(DataBundle bundle) async {
    final rows = await db.query(
      'application_settings',
      where: 'key = ?',
      whereArgs: ['seed_version'],
    );
    final current =
        rows.isEmpty ? 0 : int.tryParse(rows.first['value'] as String) ?? 0;
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM laboratory_tests'),
        ) ??
        0;
    if (current == kSeedVersion && count > 0) return false;

    await db.transaction((txn) async {
      for (final table in _clearOrder) {
        await txn.delete(table);
      }
      await _insertAll(txn, bundle);
      await txn.insert(
        'application_settings',
        {'key': 'seed_version', 'value': '$kSeedVersion'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
    return true;
  }

  Future<void> _insertAll(Transaction txn, DataBundle b) async {
    final sourceIds = b.sources.map((s) => s.id).toSet();
    final batch = txn.batch();

    for (final s in b.sources) {
      batch.insert('medical_sources', {
        'id': s.id,
        'organization': s.organization,
        'source_name': s.sourceName,
        'document_title': s.documentTitle,
        'url': s.url,
        'publication_date': s.publicationDate,
        'access_date': s.accessDate,
        'related_record': s.relatedRecord,
        'status': s.status.name,
        'reviewer_notes': s.reviewerNotes,
        'data_json': jsonEncode(sourceToJson(s)),
      });
    }

    var order = 0;
    for (final d in b.departments) {
      batch.insert('departments', {
        'id': d.id,
        'name_ar': d.name.ar,
        'name_en': d.name.en,
        'icon': d.icon,
        'sort_order': order++,
        'data_json': jsonEncode(departmentToJson(d)),
      });
    }

    for (final s in b.specimens) {
      batch.insert('specimen_types', {
        'id': s.id,
        'name_ar': s.name.ar,
        'name_en': s.name.en,
        'icon': s.icon,
        'data_json': jsonEncode(specimenToJson(s)),
      });
      final aspects = <String, Bi?>{
        'container': s.container,
        'method': s.method,
        'volume': s.volume,
        'transport': s.transport,
        'storage': s.storage,
        'stability': s.stability,
        'rejection': s.rejection,
      };
      for (final e in aspects.entries) {
        final v = e.value;
        if (v == null) continue;
        batch.insert('specimen_handling', {
          'specimen_id': s.id,
          'aspect': e.key,
          'text_ar': v.ar,
          'text_en': v.en,
        });
      }
    }

    final additives = <String, Bi>{};
    for (final t in b.tubes) {
      additives.putIfAbsent(t.additiveCode, () => t.additive);
    }
    for (final e in additives.entries) {
      batch.insert('tube_additives', {
        'code': e.key,
        'name_ar': e.value.ar,
        'name_en': e.value.en,
      });
    }

    for (final t in b.tubes) {
      batch.insert('collection_tubes', {
        'id': t.id,
        'name_ar': t.name.ar,
        'name_en': t.name.en,
        'cap_color': t.capColor,
        'additive_code': t.additiveCode,
        'draw_order': t.drawOrder,
        'model_asset': t.modelAsset,
        'data_json': jsonEncode(tubeToJson(t)),
      });
    }

    final methodIds = <String, String>{};
    for (final t in b.tests) {
      final m = t.method;
      if (m != null && !methodIds.containsKey(m)) {
        final id = 'm${methodIds.length + 1}';
        methodIds[m] = id;
        batch.insert('methodologies', {'id': id, 'name': m});
      }
    }

    for (final t in b.tests) {
      batch.insert('laboratory_tests', {
        'id': t.id,
        'department_id': t.departmentId,
        'specimen_id': t.specimenId,
        'tube_id': t.tubeId,
        'methodology_id': t.method == null ? null : methodIds[t.method],
        'name_ar': t.name.ar,
        'name_en': t.name.en,
        'abbreviation': t.abbreviation,
        'popular': t.popular ? 1 : 0,
        'status': t.status.name,
        'last_reviewed': t.lastReviewed,
        'data_json': jsonEncode(testToJson(t)),
      });
      for (final syn in t.synonyms) {
        batch.insert('test_synonyms', {'test_id': t.id, 'synonym': syn});
      }
      if (t.tubeId != null) {
        batch.insert(
          'tube_test_relations',
          {'tube_id': t.tubeId, 'test_id': t.id},
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    }

    for (final r in b.ranges) {
      batch.insert('reference_ranges', {
        'id': r.id,
        'test_id': r.testId,
        'analyte': r.analyte,
        'min_value': r.min,
        'max_value': r.max,
        'unit': r.unit,
        'age_group': r.ageGroup,
        'age_min_years': r.ageMinYears,
        'age_max_years': r.ageMaxYears,
        'sex': r.sex,
        'pregnancy': r.pregnancy ? 1 : 0,
        'specimen': r.specimen,
        'methodology': r.method,
        'kind': r.kind.name,
        'source_id': sourceIds.contains(r.sourceId) ? r.sourceId : null,
        'status': r.status.name,
        'last_reviewed': r.lastReviewed,
        'data_json': jsonEncode(rangeToJson(r)),
      });
    }

    var topicOrder = 0;
    for (final p in b.phlebotomy) {
      batch.insert('collection_instructions', {
        'id': p.id,
        'title_ar': p.title.ar,
        'title_en': p.title.en,
        'sort_order': topicOrder++,
        'data_json': jsonEncode(topicToJson(p)),
      });
    }

    for (final d in b.documents) {
      batch.insert('medical_documents', {
        'id': d.id,
        'category_id': d.categoryId,
        'title_ar': d.title.ar,
        'title_en': d.title.en,
        'asset_path': d.assetPath,
        'source_id': sourceIds.contains(d.sourceId) ? d.sourceId : null,
        'status': d.status.name,
        'data_json': jsonEncode(documentToJson(d)),
      });
    }

    for (final c in kCalculators) {
      batch.insert('calculators', {
        'id': c.id,
        'name_ar': c.name.ar,
        'name_en': c.name.en,
        'formula': c.equation,
      });
    }

    final docs = buildSearchDocs(
      departments: b.departments,
      tests: b.tests,
      tubes: b.tubes,
      ranges: b.ranges,
      specimens: b.specimens,
      documents: b.documents,
      calculators: kCalculators,
    );
    for (final d in docs) {
      batch.insert('search_index', {
        'kind': d.kind,
        'ref_id': d.id,
        'title': d.titleN,
        'body': d.text,
      });
    }

    await batch.commit(noResult: true);
  }
}

/// Convenience: counts of the main content tables.
Future<Map<String, int>> countTables(Database db) async {
  final out = <String, int>{};
  for (final t in const [
    'departments',
    'laboratory_tests',
    'reference_ranges',
    'collection_tubes',
    'specimen_types',
    'medical_sources',
    'medical_documents',
  ]) {
    out[t] = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $t')) ?? 0;
  }
  return out;
}
