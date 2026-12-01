# AL-AWNI LAB — العوني لاب

Offline-first **medical laboratory reference application** written in Flutter / Dart
(Material 3, Arabic RTL + English LTR, dark / light / system themes).

> AL-AWNI LAB is an educational and laboratory reference application. It does not replace
> professional medical judgment, clinical assessment, laboratory-specific reference intervals,
> or institutional protocols. Laboratory results must be interpreted within the patient's
> clinical context. The application does not diagnose diseases.

## Build (remote only)

No local Flutter / Android SDK is required. Upload the **contents** of this folder to the root
of a GitHub repository (keep `.github/`), open **Actions → Android Build → Run workflow**, and
download the `al-awni-lab-apk` artifact. The workflow
(`.github/workflows/android-build.yml`) runs on `ubuntu-latest`: Java 17, Flutter stable,
`flutter create --platforms=android` if `android/` is missing, `flutter pub get`, format check,
`flutter analyze` (errors fail the build; infos/warnings are reported), `flutter test`,
`flutter build apk --release`, APK verification + size report, artifact upload and logs.

`tool/patch_android.py` sets the app label (العوني لاب), adds `INTERNET` and allows loopback
cleartext traffic (needed by the local server of the 3D viewer).

## Architecture (Clean Architecture)

```
lib/
  main.dart, app.dart, app_router.dart
  core/            constants, errors, theme, utils (Bi bilingual text, Arabic normalisation), widgets
  domain/          entities, repository interface, use cases (calculators, interpretation, search engine)
  data/            models (JSON codecs), repositories (SQLite + in-memory), seed (bundled content)
  database/        AppDatabase (open/migrate/FTS5), migrations, seeder
  localization/    AppStrings (ar / en)
  services/        settings (SharedPreferences), Riverpod providers
  features/        welcome, home, departments, tests, tubes, reference_ranges, interpretation,
                   calculators, phlebotomy, specimens, pdf_library, search, settings, tools
assets/            database/schema.sql, models/tubes/*.glb, pdf/*.pdf, fonts (Tajawal, OFL), images
tool/              generate_tube_models.cjs, generate_pdfs.cjs, patch_android.py
test/              widget, calculator, interpretation, data/search, schema/migration tests
integration_test/  device test (not run by the workflow)
```

## Implemented

* Welcome screen, dashboard, bottom navigation (Home, Tests, Tubes, Tools, Settings).
* 15 departments, 59 tests, 79 reference records (reference interval / clinical decision limit /
  diagnostic threshold are distinguished), 11 specimen types, 14 phlebotomy topics.
* SQLite (`sqflite`) with 18 tables, foreign keys, indexes, versioned migrations, seeding, and an
  FTS5 search index with a normalised LIKE fallback; typo-tolerant offline search with history.
* Result interpretation (age/sex/pregnancy aware interval selection, laboratory-specific
  intervals, safe unit conversion, unit incompatibility errors, no diagnosis).
* 11 calculators (BMI, corrected calcium, anion gap, Cockcroft–Gault, CKD-EPI 2021, ANC,
  corrected reticulocytes/RPI, Mentzer, Friedewald LDL, corrected sodium, osmolality) with
  validation, formula, limitations and sources.
* Tube library: 16 real **GLB** models (PBR materials, translucent bodies, label texture) with
  rotate / zoom / reset / angle presets / compare, plus an automatic functional 2D fallback.
* Order of draw, specimen guide, PDF library (8 bundled original summaries, bookmarks, recent).

## Honest notes and deviations

* **3D models are procedurally generated** by `tool/generate_tube_models.cjs` (glTF-validator:
  0 errors). They are realistic-dimension reference models, *not* scanned manufacturer CAD.
* **Drift / Freezed / Riverpod code-generation were not used**: generated code could not be
  verified without a Flutter SDK. The database uses `sqflite` with raw SQL and plain Riverpod
  `Notifier`s. The schema, FKs, migrations and FTS5 requirements are still implemented.
* **All medical records are "Needs Review"**: sources are pointers (organisation pages / DOIs); the
  content was not machine-verified against them. Missing information is shown as
  "غير موثق / Not verified". Reference intervals are typical published values, not universal.
* Bundled PDFs are original summaries (no copyrighted PDF is redistributed). PDF zoom is pinch-based.
* Sources `ARUP`, `Mayo`, `Quest`, `Lab Tests Online`, `WHO`, `CLSI` are cited as organisations;
  no access dates are recorded.
* The code was syntax-checked with a Dart parser only. It has **not** been compiled and the tests
  **have not been run** by the author; the first GitHub Actions run is the first real build.

## Tests

`flutter test` covers: welcome flow, startup/navigation, Arabic/English + RTL/LTR, theme
switching, global search, test details/favorites, result interpretation + validation, calculators
+ validation, 3D fallback, order of draw, seed integrity (incl. GLB/PDF files), JSON codecs,
repository operations, search normalisation/typo tolerance, schema and migration plan.
Real-SQLite execution is covered only by `integration_test/` (device).
