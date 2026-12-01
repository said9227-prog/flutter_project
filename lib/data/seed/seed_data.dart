import '../../domain/entities/entities.dart';
import 'seed_departments.dart';
import 'seed_documents.dart';
import 'seed_phlebotomy.dart';
import 'seed_ranges.dart';
import 'seed_sources.dart';
import 'seed_specimens.dart';
import 'seed_tests_a.dart';
import 'seed_tests_b.dart';
import 'seed_tubes.dart';

/// All bundled content in one object.
class DataBundle {
  const DataBundle({
    required this.departments,
    required this.tests,
    required this.tubes,
    required this.ranges,
    required this.specimens,
    required this.sources,
    required this.documents,
    required this.phlebotomy,
  });

  final List<Department> departments;
  final List<LabTest> tests;
  final List<CollectionTube> tubes;
  final List<ReferenceRange> ranges;
  final List<SpecimenType> specimens;
  final List<MedicalSource> sources;
  final List<MedicalDocument> documents;
  final List<PhlebotomyTopic> phlebotomy;
}

class SeedData {
  /// Builds the bundle (tube ↔ test relations are derived from the tests).
  static DataBundle bundle() {
    final tests = <LabTest>[...seedTestsA, ...seedTestsB];
    final tubes = seedTubes
        .map((t) => t.withTests(
              tests.where((x) => x.tubeId == t.id).map((x) => x.id).toList(),
            ))
        .toList();
    return DataBundle(
      departments: seedDepartments,
      tests: tests,
      tubes: tubes,
      ranges: seedRanges,
      specimens: seedSpecimens,
      sources: seedSources,
      documents: seedDocuments,
      phlebotomy: seedPhlebotomy,
    );
  }

  /// Referential integrity check of the bundled content.
  /// Returns a list of problems (empty when consistent).
  static List<String> validate(DataBundle b) {
    final problems = <String>[];
    final depts = b.departments.map((e) => e.id).toSet();
    final specs = b.specimens.map((e) => e.id).toSet();
    final tubes = b.tubes.map((e) => e.id).toSet();
    final tests = b.tests.map((e) => e.id).toSet();
    final sources = b.sources.map((e) => e.id).toSet();

    void unique(String label, Iterable<String> ids) {
      final seen = <String>{};
      for (final id in ids) {
        if (!seen.add(id)) problems.add('duplicate $label id: $id');
      }
    }

    unique('department', b.departments.map((e) => e.id));
    unique('test', b.tests.map((e) => e.id));
    unique('tube', b.tubes.map((e) => e.id));
    unique('range', b.ranges.map((e) => e.id));
    unique('specimen', b.specimens.map((e) => e.id));
    unique('source', b.sources.map((e) => e.id));

    for (final t in b.tests) {
      if (!depts.contains(t.departmentId)) {
        problems.add('${t.id}: unknown department ${t.departmentId}');
      }
      if (!specs.contains(t.specimenId)) {
        problems.add('${t.id}: unknown specimen ${t.specimenId}');
      }
      if (t.tubeId != null && !tubes.contains(t.tubeId)) {
        problems.add('${t.id}: unknown tube ${t.tubeId}');
      }
      for (final r in t.related) {
        if (!tests.contains(r)) problems.add('${t.id}: unknown related test $r');
      }
      for (final s in t.sourceIds) {
        if (!sources.contains(s)) problems.add('${t.id}: unknown source $s');
      }
    }
    for (final r in b.ranges) {
      if (!tests.contains(r.testId)) problems.add('${r.id}: unknown test ${r.testId}');
      if (!sources.contains(r.sourceId)) problems.add('${r.id}: unknown source ${r.sourceId}');
      if (r.min == null && r.max == null && r.text == null) {
        problems.add('${r.id}: has neither value nor text');
      }
    }
    for (final d in b.departments) {
      for (final s in d.specimenIds) {
        if (!specs.contains(s)) problems.add('${d.id}: unknown specimen $s');
      }
      for (final t in d.tubeIds) {
        if (!tubes.contains(t)) problems.add('${d.id}: unknown tube $t');
      }
      if (!b.tests.any((t) => t.departmentId == d.id)) {
        problems.add('${d.id}: department has no tests');
      }
    }
    for (final s in b.specimens) {
      for (final t in s.testIds) {
        if (!tests.contains(t)) problems.add('${s.id}: unknown test $t');
      }
    }
    for (final t in b.tubes) {
      for (final s in t.sourceIds) {
        if (!sources.contains(s)) problems.add('${t.id}: unknown source $s');
      }
    }
    for (final d in b.documents) {
      if (!sources.contains(d.sourceId)) problems.add('${d.id}: unknown source ${d.sourceId}');
    }
    return problems;
  }
}
