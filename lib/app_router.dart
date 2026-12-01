import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/calculators/calculators_screen.dart';
import 'features/departments/departments_screen.dart';
import 'features/home/home_screen.dart';
import 'features/home/main_shell.dart';
import 'features/interpretation/interpretation_screen.dart';
import 'features/pdf_library/pdf_library_screen.dart';
import 'features/pdf_library/pdf_viewer_screen.dart';
import 'features/phlebotomy/phlebotomy_screen.dart';
import 'features/reference_ranges/reference_ranges_screen.dart';
import 'features/search/search_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/specimens/specimens_screen.dart';
import 'features/tests/test_detail_screen.dart';
import 'features/tests/tests_screen.dart';
import 'features/tools/tools_screen.dart';
import 'features/tubes/order_of_draw_screen.dart';
import 'features/tubes/tubes_screen.dart';
import 'features/welcome/welcome_screen.dart';
import 'services/providers.dart';

/// Builds the application router. The first launch shows the welcome screen;
/// afterwards the app opens on the home dashboard.
GoRouter buildRouter({required bool welcomeSeen}) {
  return GoRouter(
    initialLocation: welcomeSeen ? '/home' : '/welcome',
    routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/tests', builder: (_, __) => const TestsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/tubes', builder: (_, __) => const TubesScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/tools', builder: (_, __) => const ToolsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
          ]),
        ],
      ),
      GoRoute(
        path: '/test/:id',
        builder: (_, state) => TestDetailScreen(testId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/departments', builder: (_, __) => const DepartmentsScreen()),
      GoRoute(
        path: '/department/:id',
        builder: (_, state) =>
            DepartmentDetailScreen(departmentId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/order-of-draw', builder: (_, __) => const OrderOfDrawScreen()),
      GoRoute(path: '/ranges', builder: (_, __) => const ReferenceRangesScreen()),
      GoRoute(
        path: '/interpret',
        builder: (_, state) =>
            InterpretationScreen(initialTestId: state.uri.queryParameters['test']),
      ),
      GoRoute(path: '/calculators', builder: (_, __) => const CalculatorsScreen()),
      GoRoute(
        path: '/calculator/:id',
        builder: (_, state) =>
            CalculatorScreen(calculatorId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/phlebotomy', builder: (_, __) => const PhlebotomyScreen()),
      GoRoute(path: '/specimens', builder: (_, __) => const SpecimensScreen()),
      GoRoute(path: '/pdfs', builder: (_, __) => const PdfLibraryScreen()),
      GoRoute(
        path: '/pdf/:id',
        builder: (_, state) =>
            PdfViewerScreen(documentId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
      GoRoute(path: '/sources', builder: (_, __) => const SourcesScreen()),
    ],
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final seen = ref.read(settingsProvider).welcomeSeen;
  return buildRouter(welcomeSeen: seen);
});
