/// Incremental schema migrations.
///
/// Version 1 is the baseline in `assets/database/schema.sql`. Every later
/// version adds statements here. A fresh install runs the baseline and then
/// all steps from version 1 to [kSchemaVersion].
class Migrations {
  static const Map<int, List<String>> steps = {
    2: [
      'CREATE INDEX IF NOT EXISTS idx_search_history_time ON search_history (searched_at)',
      'CREATE INDEX IF NOT EXISTS idx_documents_category ON medical_documents (category_id)',
      'CREATE INDEX IF NOT EXISTS idx_ranges_source ON reference_ranges (source_id)',
    ],
  };

  /// Statements needed to move from [from] to [to] (exclusive/inclusive).
  static List<String> statementsFor(int from, int to) {
    final out = <String>[];
    for (var v = from + 1; v <= to; v++) {
      out.addAll(steps[v] ?? const <String>[]);
    }
    return out;
  }
}

/// Splits a SQL script into individual statements.
/// Full-line `--` comments are removed. Statements must not contain `;`
/// inside string literals.
List<String> splitSqlStatements(String script) {
  final cleaned = script
      .split('\n')
      .where((line) => !line.trimLeft().startsWith('--'))
      .join('\n');
  return cleaned
      .split(';')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

/// Names of the relational tables required by the specification.
const List<String> kRequiredTables = [
  'departments',
  'laboratory_tests',
  'test_synonyms',
  'reference_ranges',
  'specimen_types',
  'collection_tubes',
  'tube_additives',
  'tube_test_relations',
  'collection_instructions',
  'specimen_handling',
  'methodologies',
  'medical_sources',
  'medical_documents',
  'calculators',
  'search_history',
  'favorites',
  'recently_viewed',
  'application_settings',
];
