-- AL-AWNI LAB - SQLite schema (version 1 baseline).
-- Executed statement by statement by lib/database/app_database.dart.
-- Later schema changes live in lib/database/migrations.dart.
-- The FTS5 search index (search_index) is created in code because FTS5 may be
-- unavailable on some devices; the app then falls back to normalised LIKE search.
-- NOTE: statements are separated by semicolons; do not use semicolons in comments or strings.

CREATE TABLE IF NOT EXISTS medical_sources (
  id TEXT PRIMARY KEY,
  organization TEXT NOT NULL,
  source_name TEXT NOT NULL,
  document_title TEXT NOT NULL,
  url TEXT,
  publication_date TEXT,
  access_date TEXT,
  related_record TEXT,
  status TEXT NOT NULL CHECK (status IN ('verified', 'needsReview', 'unverified', 'outdated')),
  reviewer_notes TEXT,
  data_json TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS departments (
  id TEXT PRIMARY KEY,
  name_ar TEXT NOT NULL,
  name_en TEXT NOT NULL,
  icon TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  data_json TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS specimen_types (
  id TEXT PRIMARY KEY,
  name_ar TEXT NOT NULL,
  name_en TEXT NOT NULL,
  icon TEXT NOT NULL,
  data_json TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS tube_additives (
  code TEXT PRIMARY KEY,
  name_ar TEXT NOT NULL,
  name_en TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS collection_tubes (
  id TEXT PRIMARY KEY,
  name_ar TEXT NOT NULL,
  name_en TEXT NOT NULL,
  cap_color INTEGER NOT NULL,
  additive_code TEXT REFERENCES tube_additives (code) ON DELETE SET NULL,
  draw_order INTEGER NOT NULL DEFAULT 0 CHECK (draw_order >= 0 AND draw_order <= 6),
  model_asset TEXT NOT NULL,
  data_json TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS methodologies (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS laboratory_tests (
  id TEXT PRIMARY KEY,
  department_id TEXT NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
  specimen_id TEXT REFERENCES specimen_types (id) ON DELETE SET NULL,
  tube_id TEXT REFERENCES collection_tubes (id) ON DELETE SET NULL,
  methodology_id TEXT REFERENCES methodologies (id) ON DELETE SET NULL,
  name_ar TEXT NOT NULL,
  name_en TEXT NOT NULL,
  abbreviation TEXT NOT NULL DEFAULT '',
  popular INTEGER NOT NULL DEFAULT 0 CHECK (popular IN (0, 1)),
  status TEXT NOT NULL,
  last_reviewed TEXT,
  data_json TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS test_synonyms (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  test_id TEXT NOT NULL REFERENCES laboratory_tests (id) ON DELETE CASCADE,
  synonym TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS tube_test_relations (
  tube_id TEXT NOT NULL REFERENCES collection_tubes (id) ON DELETE CASCADE,
  test_id TEXT NOT NULL REFERENCES laboratory_tests (id) ON DELETE CASCADE,
  PRIMARY KEY (tube_id, test_id)
);

CREATE TABLE IF NOT EXISTS reference_ranges (
  id TEXT PRIMARY KEY,
  test_id TEXT NOT NULL REFERENCES laboratory_tests (id) ON DELETE CASCADE,
  analyte TEXT,
  min_value REAL,
  max_value REAL,
  unit TEXT NOT NULL,
  age_group TEXT NOT NULL,
  age_min_years REAL NOT NULL,
  age_max_years REAL NOT NULL,
  sex TEXT NOT NULL CHECK (sex IN ('any', 'M', 'F')),
  pregnancy INTEGER NOT NULL DEFAULT 0 CHECK (pregnancy IN (0, 1)),
  specimen TEXT,
  methodology TEXT,
  kind TEXT NOT NULL CHECK (kind IN ('reference', 'decisionLimit', 'diagnosticThreshold', 'critical')),
  source_id TEXT REFERENCES medical_sources (id) ON DELETE SET NULL,
  status TEXT NOT NULL,
  last_reviewed TEXT,
  data_json TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS collection_instructions (
  id TEXT PRIMARY KEY,
  title_ar TEXT NOT NULL,
  title_en TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  data_json TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS specimen_handling (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  specimen_id TEXT NOT NULL REFERENCES specimen_types (id) ON DELETE CASCADE,
  aspect TEXT NOT NULL,
  text_ar TEXT NOT NULL,
  text_en TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS medical_documents (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL,
  title_ar TEXT NOT NULL,
  title_en TEXT NOT NULL,
  asset_path TEXT NOT NULL,
  source_id TEXT REFERENCES medical_sources (id) ON DELETE SET NULL,
  status TEXT NOT NULL,
  data_json TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS calculators (
  id TEXT PRIMARY KEY,
  name_ar TEXT NOT NULL,
  name_en TEXT NOT NULL,
  formula TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS search_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  query TEXT NOT NULL UNIQUE,
  searched_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS favorites (
  kind TEXT NOT NULL,
  ref_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (kind, ref_id)
);

CREATE TABLE IF NOT EXISTS recently_viewed (
  kind TEXT NOT NULL,
  ref_id TEXT NOT NULL,
  viewed_at INTEGER NOT NULL,
  PRIMARY KEY (kind, ref_id)
);

CREATE TABLE IF NOT EXISTS application_settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_tests_department ON laboratory_tests (department_id);
CREATE INDEX IF NOT EXISTS idx_tests_tube ON laboratory_tests (tube_id);
CREATE INDEX IF NOT EXISTS idx_tests_specimen ON laboratory_tests (specimen_id);
CREATE INDEX IF NOT EXISTS idx_tests_abbreviation ON laboratory_tests (abbreviation);
CREATE INDEX IF NOT EXISTS idx_tests_popular ON laboratory_tests (popular);
CREATE INDEX IF NOT EXISTS idx_synonyms_test ON test_synonyms (test_id);
CREATE INDEX IF NOT EXISTS idx_synonyms_text ON test_synonyms (synonym);
CREATE INDEX IF NOT EXISTS idx_ranges_test ON reference_ranges (test_id);
CREATE INDEX IF NOT EXISTS idx_ranges_kind ON reference_ranges (kind);
CREATE INDEX IF NOT EXISTS idx_tube_relations_test ON tube_test_relations (test_id);
CREATE INDEX IF NOT EXISTS idx_handling_specimen ON specimen_handling (specimen_id);
CREATE INDEX IF NOT EXISTS idx_recent_time ON recently_viewed (viewed_at);
