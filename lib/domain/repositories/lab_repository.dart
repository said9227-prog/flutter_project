import '../entities/entities.dart';

/// Read/write access to all laboratory content and user data.
///
/// Implementations: [SqliteLabRepository] (production, SQLite + FTS5) and
/// [MemoryLabRepository] (tests and error-recovery mode).
abstract class LabRepository {
  List<Department> get departments;
  List<LabTest> get tests;
  List<CollectionTube> get tubes;
  List<ReferenceRange> get ranges;
  List<SpecimenType> get specimens;
  List<MedicalSource> get sources;
  List<MedicalDocument> get documents;
  List<PhlebotomyTopic> get phlebotomy;
  DatabaseInfo get info;

  Set<String> get favorites;
  List<String> get searchHistory;
  List<String> recent(String kind);

  Future<List<SearchResult>> search(String query, {String? kind});
  List<String> suggestions(String prefix, {int limit = 6});
  Future<void> addSearchHistory(String query);
  Future<void> clearSearchHistory();
  Future<void> toggleFavorite(String testId);
  Future<void> markViewed(String kind, String id);
  String? getSetting(String key);
  Future<void> setSetting(String key, String value);

  // ------------------------------------------------------------- lookups

  LabTest? testById(String id) {
    for (final t in tests) {
      if (t.id == id) return t;
    }
    return null;
  }

  Department? departmentById(String id) {
    for (final d in departments) {
      if (d.id == id) return d;
    }
    return null;
  }

  CollectionTube? tubeById(String? id) {
    if (id == null) return null;
    for (final t in tubes) {
      if (t.id == id) return t;
    }
    return null;
  }

  SpecimenType? specimenById(String? id) {
    if (id == null) return null;
    for (final s in specimens) {
      if (s.id == id) return s;
    }
    return null;
  }

  MedicalSource? sourceById(String id) {
    for (final s in sources) {
      if (s.id == id) return s;
    }
    return null;
  }

  MedicalDocument? documentById(String id) {
    for (final d in documents) {
      if (d.id == id) return d;
    }
    return null;
  }

  List<MedicalSource> sourcesFor(List<String> ids) {
    final out = <MedicalSource>[];
    for (final id in ids) {
      final s = sourceById(id);
      if (s != null) out.add(s);
    }
    return out;
  }

  List<LabTest> testsForDepartment(String departmentId) =>
      tests.where((t) => t.departmentId == departmentId).toList();

  List<ReferenceRange> rangesForTest(String testId) =>
      ranges.where((r) => r.testId == testId).toList();

  /// Tubes that belong to the order-of-draw sequence, sorted.
  List<CollectionTube> get orderOfDraw {
    final list = tubes.where((t) => t.drawOrder > 0).toList();
    list.sort((a, b) => a.drawOrder.compareTo(b.drawOrder));
    return list;
  }

  /// Tests that have at least one numeric reference record.
  List<LabTest> get testsWithRanges {
    final ids = <String>{};
    for (final r in ranges) {
      if (r.min != null || r.max != null) ids.add(r.testId);
    }
    return tests.where((t) => ids.contains(t.id)).toList();
  }
}
