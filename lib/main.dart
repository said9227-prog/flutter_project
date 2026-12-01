import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/repositories/memory_lab_repository.dart';
import 'data/repositories/sqlite_lab_repository.dart';
import 'database/app_database.dart';
import 'domain/repositories/lab_repository.dart';
import 'services/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');
  final prefs = await SharedPreferences.getInstance();

  // Offline-first: open (and seed) the SQLite database. If anything fails the
  // application keeps working from the bundled in-memory content.
  LabRepository repository;
  try {
    final database = await AppDatabase.open();
    repository = await SqliteLabRepository.create(database);
  } catch (error, stack) {
    debugPrint('Database unavailable, using in-memory content: $error\n$stack');
    repository = MemoryLabRepository();
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        labRepositoryProvider.overrideWithValue(repository),
      ],
      child: const AlAwniLabApp(),
    ),
  );
}
