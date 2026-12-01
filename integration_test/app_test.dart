import 'package:al_awni_lab/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Runs on a real device / emulator (not part of the GitHub Actions build):
///   flutter test integration_test
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first launch: welcome, dashboard and search', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Welcome screen -> greeting -> dashboard.
    if (find.byKey(const Key('welcomeButton')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('welcomeButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('welcomeMessage')), findsOneWidget);
      await tester.tap(find.byKey(const Key('continueButton')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('homeSearchBar')), findsOneWidget);

    // Offline search on the real SQLite database.
    await tester.tap(find.byKey(const Key('homeSearchBar')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('globalSearchField')), 'cbc');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsWidgets);
  });
}
