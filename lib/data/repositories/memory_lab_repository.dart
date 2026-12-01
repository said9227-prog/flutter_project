import '../../core/constants/app_constants.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/lab_repository.dart';
import '../../domain/usecases/calculators.dart';
import '../../domain/usecases/search_engine.dart';
import '../seed/seed_data.dart';

/// In-memory repository built from the bundled seed content.
///
/// Used by the automated tests and as the error-recovery mode when SQLite
/// cannot be opened. It is also the base class of the SQLite repository.
class MemoryLabRepository extends LabRepository {
  MemoryLabRepository({
    DataBundle? bundle,
    Set<String>? favorites,
    List<String>? history,
    Map<String, List<String>>? recents,
    Map<String, String>? settings,
    this.engineName = 'memory',
    this.searchModeName = 'memory',
  })  : data = bundle ?? SeedData.bundle(),
        _favorites = {...?favorites},
        _history = [...?history],
        _recents = {
          for (final e in (recents ?? const <String, List<String>>{}).entries)
            e.key: [...e.value],
        },
        _settings = {...?settings} {
    searchEngine = SearchEngine(buildSearchDocs(
      departments: data.departments,
      tests: data.tests,
      tubes: data.tubes,
      ranges: data.ranges,
      specimens: data.specimens,
      documents: data.documents,
      calculators: kCalculators,
    ));
  }

  final DataBundle data;
  final String engineName;
  final String searchModeName;
  late final SearchEngine searchEngine;

  final Set<String> _favorites;
  final List<String> _history;
  final Map<String, List<String>> _recents;
  final Map<String, String> _settings;

  @override
  List<Department> get departments => data.departments;
  @override
  List<LabTest> get tests => data.tests;
  @override
  List<CollectionTube> get tubes => data.tubes;
  @override
  List<ReferenceRange> get ranges => data.ranges;
  @override
  List<SpecimenType> get specimens => data.specimens;
  @override
  List<MedicalSource> get sources => data.sources;
  @override
  List<MedicalDocument> get documents => data.documents;
  @override
  List<PhlebotomyTopic> get phlebotomy => data.phlebotomy;

  @override
  DatabaseInfo get info => DatabaseInfo(
        engine: engineName,
        schemaVersion: kSchemaVersion,
        searchMode: searchModeName,
        counts: {
          'departments': departments.length,
          'laboratory_tests': tests.length,
          'reference_ranges': ranges.length,
          'collection_tubes': tubes.length,
          'specimen_types': specimens.length,
          'medical_sources': sources.length,
          'medical_documents': documents.length,
        },
      );

  @override
  Set<String> get favorites => Set.unmodifiable(_favorites);

  @override
  List<String> get searchHistory => List.unmodifiable(_history);

  @override
  List<String> recent(String kind) =>
      List.unmodifiable(_recents[kind] ?? const <String>[]);

  @override
  Future<List<SearchResult>> search(String query, {String? kind}) async =>
      searchEngine.search(query, kind: kind);

  @override
  List<String> suggestions(String prefix, {int limit = 6}) =>
      searchEngine.suggestions(prefix, limit: limit);

  @override
  Future<void> addSearchHistory(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    _history.remove(q);
    _history.insert(0, q);
    if (_history.length > 20) _history.removeRange(20, _history.length);
  }

  @override
  Future<void> clearSearchHistory() async => _history.clear();

  @override
  Future<void> toggleFavorite(String testId) async {
    if (!_favorites.remove(testId)) _favorites.add(testId);
  }

  @override
  Future<void> markViewed(String kind, String id) async {
    final list = _recents.putIfAbsent(kind, () => <String>[]);
    list.remove(id);
    list.insert(0, id);
    if (list.length > 12) list.removeRange(12, list.length);
  }

  @override
  String? getSetting(String key) => _settings[key];

  @override
  Future<void> setSetting(String key, String value) async {
    _settings[key] = value;
  }
}
