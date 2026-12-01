import 'dart:io';

import 'package:al_awni_lab/core/utils/text_utils.dart';
import 'package:al_awni_lab/data/models/entity_json.dart';
import 'package:al_awni_lab/data/repositories/memory_lab_repository.dart';
import 'package:al_awni_lab/data/seed/seed_data.dart';
import 'package:al_awni_lab/domain/entities/entities.dart';
import 'package:al_awni_lab/localization/app_strings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final bundle = SeedData.bundle();

  group('seed content integrity', () {
    test('has no broken references or duplicates', () {
      expect(SeedData.validate(bundle), isEmpty);
    });

    test('contains the 15 departments, each with tests', () {
      expect(bundle.departments.length, 15);
      for (final d in bundle.departments) {
        expect(bundle.tests.where((t) => t.departmentId == d.id), isNotEmpty, reason: d.id);
        expect(d.name.ar, isNotEmpty);
        expect(d.name.en, isNotEmpty);
        expect(d.description.en, isNotEmpty);
      }
    });

    test('contains all required tube families with real GLB files', () {
      const required = [
        'red', 'gold', 'yellow', 'light_blue', 'black', 'green', 'light_green',
        'lavender', 'pink', 'gray', 'royal_blue', 'tan', 'white', 'culture',
        'esr', 'special',
      ];
      expect(bundle.tubes.map((t) => t.id), containsAll(required));
      for (final t in bundle.tubes) {
        final file = File(t.modelAsset);
        expect(file.existsSync(), isTrue, reason: t.modelAsset);
        final bytes = file.readAsBytesSync();
        expect(String.fromCharCodes(bytes.sublist(0, 4)), 'glTF', reason: t.id);
        expect(bytes.length, greaterThan(10000), reason: t.id);
        expect(t.variations.isEmpty, isFalse, reason: t.id);
        expect(t.mixing.isEmpty, isFalse, reason: t.id);
      }
    });

    test('order of draw has all six groups in sequence', () {
      final repo = MemoryLabRepository();
      final orders = repo.orderOfDraw.map((t) => t.drawOrder).toList();
      expect(orders.toSet(), {1, 2, 3, 4, 5, 6});
      final sorted = [...orders]..sort();
      expect(orders, sorted);
    });

    test('bundled PDFs exist and are real PDF files', () {
      expect(bundle.documents.length, greaterThanOrEqualTo(8));
      for (final d in bundle.documents) {
        final bytes = File(d.assetPath).readAsBytesSync();
        expect(String.fromCharCodes(bytes.sublist(0, 5)), '%PDF-', reason: d.id);
      }
    });

    test('every source is honestly marked (nothing claimed verified)', () {
      for (final s in bundle.sources) {
        expect(s.status, isNot(VerificationStatus.verified), reason: s.id);
      }
      for (final t in bundle.tests) {
        expect(t.status, isNot(VerificationStatus.verified), reason: t.id);
      }
    });

    test('reference ranges distinguish kinds and carry units', () {
      final kinds = bundle.ranges.map((r) => r.kind).toSet();
      expect(kinds, containsAll([RangeKind.reference, RangeKind.decisionLimit, RangeKind.diagnosticThreshold]));
      for (final r in bundle.ranges) {
        expect(r.unit, isNotEmpty, reason: r.id);
        if (r.min != null && r.max != null) {
          expect(r.min! <= r.max!, isTrue, reason: r.id);
        }
      }
    });
  });

  group('JSON codecs (SQLite data_json columns) round trip', () {
    test('tests, tubes and ranges', () {
      final t = bundle.tests.firstWhere((x) => x.id == 'cbc');
      final t2 = testFromJson(testToJson(t));
      expect(t2.name, t.name);
      expect(t2.sections.keys, t.sections.keys);
      expect(t2.related, t.related);

      final tube = bundle.tubes.firstWhere((x) => x.id == 'gold');
      final tube2 = tubeFromJson(tubeToJson(tube));
      expect(tube2.capColor, tube.capColor);
      expect(tube2.testIds, tube.testIds);
      expect(tube.testIds, isNotEmpty);

      final r = bundle.ranges.firstWhere((x) => x.id == 'hb_m');
      final r2 = rangeFromJson(rangeToJson(r));
      expect(r2.min, r.min);
      expect(r2.max, r.max);
      expect(r2.analyteKey, 'cbc:Hemoglobin');
      expect(r2.kind, r.kind);
    });

    test('specimens, departments, sources, documents and topics', () {
      expect(specimenFromJson(specimenToJson(bundle.specimens.first)).name, bundle.specimens.first.name);
      expect(departmentFromJson(departmentToJson(bundle.departments.first)).id, bundle.departments.first.id);
      expect(sourceFromJson(sourceToJson(bundle.sources.first)).url, bundle.sources.first.url);
      expect(documentFromJson(documentToJson(bundle.documents.first)).assetPath, bundle.documents.first.assetPath);
      expect(topicFromJson(topicToJson(bundle.phlebotomy.first)).steps.length, bundle.phlebotomy.first.steps.length);
    });
  });

  group('repository operations (in-memory implementation)', () {
    test('favorites toggle', () async {
      final repo = MemoryLabRepository();
      expect(repo.favorites, isEmpty);
      await repo.toggleFavorite('cbc');
      expect(repo.favorites, {'cbc'});
      await repo.toggleFavorite('cbc');
      expect(repo.favorites, isEmpty);
    });

    test('recently viewed is most-recent-first without duplicates', () async {
      final repo = MemoryLabRepository();
      await repo.markViewed('test', 'cbc');
      await repo.markViewed('test', 'glucose');
      await repo.markViewed('test', 'cbc');
      expect(repo.recent('test'), ['cbc', 'glucose']);
      expect(repo.recent('document'), isEmpty);
    });

    test('search history dedupes, orders and clears', () async {
      final repo = MemoryLabRepository();
      await repo.addSearchHistory('cbc');
      await repo.addSearchHistory('glucose');
      await repo.addSearchHistory('cbc');
      await repo.addSearchHistory('   ');
      expect(repo.searchHistory, ['cbc', 'glucose']);
      await repo.clearSearchHistory();
      expect(repo.searchHistory, isEmpty);
    });

    test('settings are stored per key', () async {
      final repo = MemoryLabRepository();
      expect(repo.getSetting('x'), isNull);
      await repo.setSetting('x', '1');
      expect(repo.getSetting('x'), '1');
    });

    test('lookups and database info', () {
      final repo = MemoryLabRepository();
      expect(repo.testById('cbc')!.abbreviation, 'CBC');
      expect(repo.testById('nope'), isNull);
      expect(repo.testsForDepartment('hematology'), isNotEmpty);
      expect(repo.rangesForTest('cbc').length, greaterThan(5));
      expect(repo.info.counts['departments'], 15);
      expect(repo.testsWithRanges, isNotEmpty);
    });
  });

  group('offline search', () {
    final repo = MemoryLabRepository();

    test('finds tests by abbreviation, English and Arabic names', () async {
      expect((await repo.search('cbc')).first.id, 'cbc');
      expect((await repo.search('complete blood')).map((r) => r.id), contains('cbc'));
      expect((await repo.search('تعداد الدم')).map((r) => r.id), contains('cbc'));
    });

    test('normalises Arabic text (alef, diacritics, digits)', () async {
      expect(normalizeText('أَلْبُومِين'), normalizeText('البومين'));
      expect((await repo.search('البومين')).map((r) => r.id), contains('alb'));
      expect(normalizeText('١٢٣'), '123');
    });

    test('is typo tolerant', () async {
      final r = await repo.search('creatnine');
      expect(r.map((x) => x.id), contains('creat'));
    });

    test('searches tube colours, additives, departments and specimens', () async {
      expect((await repo.search('lavender')).map((r) => r.id), contains('lavender'));
      expect((await repo.search('EDTA', kind: 'tube')).map((r) => r.id), contains('lavender'));
      expect((await repo.search('hematology', kind: 'department')).map((r) => r.id), contains('hematology'));
      expect((await repo.search('serum', kind: 'specimen')).map((r) => r.id), contains('serum'));
    });

    test('searches reference ranges, calculators and documents', () async {
      expect((await repo.search('reference range hemoglobin', kind: 'range')).map((r) => r.id), contains('cbc'));
      expect((await repo.search('anion gap', kind: 'calculator')).map((r) => r.id), contains('anion_gap'));
      expect((await repo.search('order of draw', kind: 'document')).map((r) => r.id), contains('doc_order_of_draw'));
    });

    test('kind filter restricts results and empty query returns nothing', () async {
      final r = await repo.search('red', kind: 'tube');
      expect(r, isNotEmpty);
      expect(r.every((x) => x.kind == 'tube'), isTrue);
      expect(await repo.search('   '), isEmpty);
      expect(await repo.search('zzzzqqqq'), isEmpty);
    });

    test('suggestions complete a prefix', () {
      expect(repo.suggestions('hemo'), isNotEmpty);
      expect(repo.suggestions(''), isEmpty);
    });
  });

  group('text utilities', () {
    test('levenshtein', () {
      expect(levenshtein('kitten', 'sitting'), 3);
      expect(levenshtein('', 'abc'), 3);
      expect(levenshtein('same', 'same'), 0);
    });

    test('parseNumber', () {
      expect(parseNumber('12,5'), 12.5);
      expect(parseNumber('٣٫٥'), 3.5);
      expect(parseNumber(''), isNull);
      expect(parseNumber('abc'), isNull);
      expect(parseNumber('NaN'), isNull);
    });

    test('formatNumber uses Latin digits with grouping', () {
      expect(formatNumber(1234.5, maxDecimals: 1), '1,234.5');
      expect(formatNumber(2.0), '2');
    });
  });

  group('localization tables', () {
    test('Arabic and English define exactly the same keys', () {
      expect(AppStrings.arabicKeys, AppStrings.englishKeys);
    });

    test('welcome strings and fallback', () {
      const ar = Locale('ar');
      const en = Locale('en');
      expect(AppStrings(ar).t('welcome_button'), 'مرحبا');
      expect(AppStrings(ar).t('welcome_message'), 'مرحباً بك في العوني لاب.');
      expect(AppStrings(en).t('welcome_message'), 'Welcome to AL-AWNI LAB.');
      expect(AppStrings(en).t('missing_key_xyz'), 'missing_key_xyz');
      expect(AppStrings(ar).isArabic, isTrue);
      expect(AppStrings(en).isArabic, isFalse);
    });
  });
}
