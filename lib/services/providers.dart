import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/repositories/lab_repository.dart';
import '../domain/usecases/interpretation.dart';
import 'settings_service.dart';

/// Overridden in `main()` (and in tests).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

/// Overridden in `main()` (and in tests).
final labRepositoryProvider = Provider<LabRepository>(
  (ref) => throw UnimplementedError('labRepositoryProvider must be overridden'),
);

// ---------------------------------------------------------------- settings

class SettingsNotifier extends Notifier<AppSettings> {
  SettingsService get _service =>
      SettingsService(ref.read(sharedPreferencesProvider));

  @override
  AppSettings build() => _service.load();

  Future<void> setLanguage(String code) async {
    state = state.copyWith(languageCode: code);
    await _service.setLanguage(code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _service.setThemeMode(mode);
  }

  Future<void> setTextScale(double scale) async {
    state = state.copyWith(textScale: scale);
    await _service.setTextScale(scale);
  }

  Future<void> markWelcomeSeen() async {
    state = state.copyWith(welcomeSeen: true);
    await _service.setWelcomeSeen(true);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

// ------------------------------------------------------- favorites / recent

class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {...ref.read(labRepositoryProvider).favorites};

  Future<void> toggle(String testId) async {
    final repo = ref.read(labRepositoryProvider);
    await repo.toggleFavorite(testId);
    state = {...repo.favorites};
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, Set<String>>(FavoritesNotifier.new);

class RecentNotifier extends Notifier<List<String>> {
  RecentNotifier(this.kind);

  final String kind;

  @override
  List<String> build() => [...ref.read(labRepositoryProvider).recent(kind)];

  Future<void> view(String id) async {
    final repo = ref.read(labRepositoryProvider);
    await repo.markViewed(kind, id);
    state = [...repo.recent(kind)];
  }
}

final recentTestsProvider =
    NotifierProvider<RecentNotifier, List<String>>(() => RecentNotifier('test'));

final recentDocumentsProvider = NotifierProvider<RecentNotifier, List<String>>(
  () => RecentNotifier('document'),
);

// ------------------------------------------------------------- search history

class SearchHistoryNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [...ref.read(labRepositoryProvider).searchHistory];

  Future<void> add(String query) async {
    final repo = ref.read(labRepositoryProvider);
    await repo.addSearchHistory(query);
    state = [...repo.searchHistory];
  }

  Future<void> clear() async {
    final repo = ref.read(labRepositoryProvider);
    await repo.clearSearchHistory();
    state = const [];
  }
}

final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, List<String>>(SearchHistoryNotifier.new);

// --------------------------------------------------------------- tubes / 3D

class SelectedTubeNotifier extends Notifier<String> {
  @override
  String build() => 'red';

  void select(String id) => state = id;
}

final selectedTubeProvider =
    NotifierProvider<SelectedTubeNotifier, String>(SelectedTubeNotifier.new);

/// Whether the real 3D viewer is enabled. Switched off automatically when 3D
/// initialisation fails (the 2D fallback is then used).
class Tube3dNotifier extends Notifier<bool> {
  Tube3dNotifier([this._initial = true]);

  final bool _initial;

  @override
  bool build() => _initial;

  void setEnabled(bool value) => state = value;
}

final tube3dEnabledProvider =
    NotifierProvider<Tube3dNotifier, bool>(Tube3dNotifier.new);

// --------------------------------------------------- laboratory-specific data

class CustomIntervalsNotifier extends Notifier<List<CustomInterval>> {
  static const String key = 'custom_intervals';

  @override
  List<CustomInterval> build() {
    final raw = ref.read(labRepositoryProvider).getSetting(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => CustomInterval.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> upsert(CustomInterval interval) async {
    final next = [
      for (final c in state)
        if (c.analyteKey != interval.analyteKey) c,
      interval,
    ];
    state = next;
    await _persist();
  }

  Future<void> remove(String analyteKey) async {
    state = [
      for (final c in state)
        if (c.analyteKey != analyteKey) c,
    ];
    await _persist();
  }

  Future<void> _persist() => ref
      .read(labRepositoryProvider)
      .setSetting(key, jsonEncode(state.map((c) => c.toJson()).toList()));
}

final customIntervalsProvider =
    NotifierProvider<CustomIntervalsNotifier, List<CustomInterval>>(
  CustomIntervalsNotifier.new,
);

/// PDF bookmarks: document id -> bookmarked pages.
class PdfBookmarksNotifier extends Notifier<Map<String, List<int>>> {
  static const String key = 'pdf_bookmarks';

  @override
  Map<String, List<int>> build() {
    final raw = ref.read(labRepositoryProvider).getSetting(key);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final map = jsonDecode(raw) as Map;
      return {
        for (final e in map.entries)
          e.key as String: (e.value as List).map((v) => (v as num).toInt()).toList(),
      };
    } catch (_) {
      return const {};
    }
  }

  Future<void> toggle(String docId, int page) async {
    final pages = [...(state[docId] ?? const <int>[])];
    if (!pages.remove(page)) pages.add(page);
    pages.sort();
    state = {...state, docId: pages};
    await ref.read(labRepositoryProvider).setSetting(key, jsonEncode(state));
  }
}

final pdfBookmarksProvider =
    NotifierProvider<PdfBookmarksNotifier, Map<String, List<int>>>(
  PdfBookmarksNotifier.new,
);
