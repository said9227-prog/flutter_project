import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';
import '../entities/entities.dart';
import 'calculators.dart';

/// One searchable record (also the content of the FTS5 table).
class SearchDoc {
  SearchDoc({
    required this.kind,
    required this.id,
    required this.title,
    required String titleText,
    required String bodyText,
    this.subtitle,
  })  : titleN = normalizeText(titleText),
        text = normalizeText('$titleText $bodyText') {
    words = titleN.split(' ').where((w) => w.isNotEmpty).toList();
  }

  final String kind;
  final String id;
  final Bi title;
  final Bi? subtitle;
  final String titleN;
  final String text;
  late final List<String> words;

  String get key => '$kind:$id';

  SearchResult toResult() =>
      SearchResult(kind: kind, id: id, title: title, subtitle: subtitle);
}

/// Pure-Dart offline search: normalised prefix matching with a typo-tolerant
/// fallback. It is also the recovery path when SQLite FTS5 is unavailable.
class SearchEngine {
  SearchEngine(this.docs);

  final List<SearchDoc> docs;

  List<SearchResult> search(String query, {String? kind, int limit = 60}) {
    final tokens = normalizeText(query)
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return const [];
    var results = _run(tokens, kind, false, limit);
    if (results.isEmpty) results = _run(tokens, kind, true, limit);
    return results;
  }

  List<SearchResult> _run(
    List<String> tokens,
    String? kind,
    bool fuzzy,
    int limit,
  ) {
    final scored = <MapEntry<SearchDoc, double>>[];
    for (final d in docs) {
      if (kind != null && d.kind != kind) continue;
      var total = 0.0;
      var ok = true;
      for (final t in tokens) {
        final s = _score(d, t, fuzzy);
        if (s == 0) {
          ok = false;
          break;
        }
        total += s;
      }
      if (ok) scored.add(MapEntry(d, total + (d.kind == 'test' ? 0.5 : 0.0)));
    }
    scored.sort((a, b) {
      final c = b.value.compareTo(a.value);
      if (c != 0) return c;
      return a.key.titleN.compareTo(b.key.titleN);
    });
    return scored.take(limit).map((e) => e.key.toResult()).toList();
  }

  double _score(SearchDoc d, String token, bool fuzzy) {
    if (d.titleN == token) return 10;
    if (d.titleN.startsWith(token)) return 6;
    for (final w in d.words) {
      if (w == token) return 5;
    }
    for (final w in d.words) {
      if (w.startsWith(token)) return 4;
    }
    if (d.text.contains(token)) return 2;
    if (fuzzy && token.length >= 4) {
      final allowed = token.length >= 8 ? 2 : 1;
      for (final w in d.words) {
        final cut = w.length > token.length ? w.substring(0, token.length) : w;
        if ((cut.length - token.length).abs() <= allowed &&
            levenshtein(token, cut) <= allowed) {
          return 1;
        }
      }
    }
    return 0;
  }

  /// Title-based suggestions for an incomplete query.
  List<String> suggestions(String prefix, {int limit = 6}) {
    final p = normalizeText(prefix);
    if (p.isEmpty) return const [];
    final out = <String>[];
    for (final d in docs) {
      if (d.kind != 'test' && d.kind != 'department' && d.kind != 'tube') {
        continue;
      }
      final hit = d.words.any((w) => w.startsWith(p)) || d.titleN.startsWith(p);
      if (hit) {
        final t = d.title.en.isNotEmpty ? d.title.en : d.title.ar;
        if (!out.contains(t)) out.add(t);
        if (out.length >= limit) break;
      }
    }
    return out;
  }
}

/// Builds the search documents for every searchable record type.
List<SearchDoc> buildSearchDocs({
  required List<Department> departments,
  required List<LabTest> tests,
  required List<CollectionTube> tubes,
  required List<ReferenceRange> ranges,
  required List<SpecimenType> specimens,
  required List<MedicalDocument> documents,
  List<CalculatorDef>? calculators,
}) {
  final deptById = {for (final d in departments) d.id: d};
  final specById = {for (final s in specimens) s.id: s};
  final tubeById = {for (final t in tubes) t.id: t};
  final testById = {for (final t in tests) t.id: t};
  final docs = <SearchDoc>[];

  for (final t in tests) {
    final d = deptById[t.departmentId];
    final s = specById[t.specimenId];
    final tube = t.tubeId == null ? null : tubeById[t.tubeId];
    docs.add(SearchDoc(
      kind: 'test',
      id: t.id,
      title: t.name,
      subtitle: d?.name,
      titleText:
          '${t.name.ar} ${t.name.en} ${t.abbreviation} ${t.synonyms.join(' ')}',
      bodyText: [
        if (d != null) '${d.name.ar} ${d.name.en}',
        if (s != null) '${s.name.ar} ${s.name.en}',
        if (tube != null)
          '${tube.name.ar} ${tube.name.en} ${tube.capColorName.ar} ${tube.capColorName.en} ${tube.additive.en} ${tube.additiveCode}',
        t.purpose.ar,
        t.purpose.en,
        t.method ?? '',
      ].join(' '),
    ));
  }

  for (final d in departments) {
    docs.add(SearchDoc(
      kind: 'department',
      id: d.id,
      title: d.name,
      subtitle: d.description,
      titleText: '${d.name.ar} ${d.name.en}',
      bodyText: '${d.description.ar} ${d.description.en}',
    ));
  }

  for (final t in tubes) {
    docs.add(SearchDoc(
      kind: 'tube',
      id: t.id,
      title: t.name,
      subtitle: t.additive,
      titleText:
          '${t.name.ar} ${t.name.en} ${t.capColorName.ar} ${t.capColorName.en} ${t.additiveCode}',
      bodyText:
          '${t.additive.ar} ${t.additive.en} ${t.specimen.ar} ${t.specimen.en} ${t.commonTests.ar} ${t.commonTests.en} ${t.applications.en}',
    ));
  }

  for (final s in specimens) {
    docs.add(SearchDoc(
      kind: 'specimen',
      id: s.id,
      title: s.name,
      subtitle: s.container,
      titleText: '${s.name.ar} ${s.name.en}',
      bodyText: '${s.container.en} ${s.container.ar} ${s.method.en}',
    ));
  }

  final rangeTests = <String>{};
  for (final r in ranges) {
    rangeTests.add(r.testId);
  }
  for (final id in rangeTests) {
    final t = testById[id];
    if (t == null) continue;
    final analytes = ranges
        .where((r) => r.testId == id)
        .map((r) => '${r.analyte ?? ''} ${r.unit}')
        .join(' ');
    docs.add(SearchDoc(
      kind: 'range',
      id: id,
      title: Bi('الفترة المرجعية — ${t.name.ar}', 'Reference range — ${t.name.en}'),
      subtitle: t.name,
      titleText:
          'reference range interval فترة مرجعية نطاق مرجعي ${t.name.ar} ${t.name.en} ${t.abbreviation}',
      bodyText: analytes,
    ));
  }

  for (final c in calculators ?? const <CalculatorDef>[]) {
    docs.add(SearchDoc(
      kind: 'calculator',
      id: c.id,
      title: c.name,
      subtitle: const Bi('حاسبة طبية', 'Medical calculator'),
      titleText: '${c.name.ar} ${c.name.en} calculator حاسبة',
      bodyText: c.equation,
    ));
  }

  for (final m in documents) {
    docs.add(SearchDoc(
      kind: 'document',
      id: m.id,
      title: m.title,
      subtitle: m.description,
      titleText: '${m.title.ar} ${m.title.en} pdf',
      bodyText: '${m.description.ar} ${m.description.en} ${m.categoryId}',
    ));
  }
  return docs;
}
