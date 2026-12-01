import 'package:al_awni_lab/app.dart';
import 'package:al_awni_lab/app_router.dart';
import 'package:al_awni_lab/data/repositories/memory_lab_repository.dart';
import 'package:al_awni_lab/services/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pumps the real application with the in-memory repository (no SQLite and no
/// WebView needed) and the 3D viewer disabled (2D fallback active).
Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  bool welcomeSeen = true,
  String language = 'en',
  ThemeMode theme = ThemeMode.dark,
  bool enable3d = false,
}) async {
  SharedPreferences.setMockInitialValues({
    'welcome_seen': welcomeSeen,
    'language_code': language,
    'theme_mode': theme.name,
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        labRepositoryProvider.overrideWithValue(MemoryLabRepository()),
        tube3dEnabledProvider.overrideWith(() => Tube3dNotifier(enable3d)),
      ],
      child: const AlAwniLabApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

/// Navigates the running app to [location] using the application router.
Future<void> goTo(WidgetTester tester, String location) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(AlAwniLabApp)),
  );
  // Not awaited: push completes only when the page is popped.
  // ignore: unawaited_futures
  container.read(routerProvider).push(location);
  await tester.pumpAndSettle();
}
