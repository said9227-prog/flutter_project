import 'package:al_awni_lab/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  group('Welcome screen', () {
    testWidgets('button shows the greeting and continues to the dashboard',
        (tester) async {
      final prefs = await pumpApp(tester, welcomeSeen: false, language: 'ar');

      // Initial state: only the button is visible.
      expect(find.byKey(const Key('welcomeButton')), findsOneWidget);
      expect(find.text('مرحبا'), findsOneWidget);
      expect(find.byKey(const Key('welcomeMessage')), findsNothing);

      await tester.tap(find.byKey(const Key('welcomeButton')));
      await tester.pumpAndSettle();
      expect(find.text('مرحباً بك في العوني لاب.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('continueButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('mainNavigationBar')), findsOneWidget);
      expect(find.byKey(const Key('homeSearchBar')), findsOneWidget);
      expect(prefs.getBool('welcome_seen'), isTrue);
    });
  });

  group('Application startup and navigation', () {
    testWidgets('starts on the dashboard and reaches every tab',
        (tester) async {
      await pumpApp(tester);
      expect(find.byKey(const Key('homeSearchBar')), findsOneWidget);
      expect(find.text('Laboratory departments'), findsOneWidget);

      await tester.tap(find.text('Tests').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('testsSearchField')), findsOneWidget);

      await tester.tap(find.text('Tubes').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tubeInfoHeader')), findsOneWidget);

      await tester.tap(find.text('Tools').first);
      await tester.pumpAndSettle();
      expect(find.text('Reference Ranges'), findsOneWidget);

      await tester.tap(find.text('Settings').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('themeToggle')), findsOneWidget);

      await tester.tap(find.text('Home').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('homeSearchBar')), findsOneWidget);
    });

    testWidgets('quick action opens a real feature screen', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Medical Calculators').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('calc_bmi')), findsOneWidget);
    });
  });

  group('Localization and layout direction', () {
    testWidgets('Arabic is RTL and switching to English gives LTR',
        (tester) async {
      await pumpApp(tester, language: 'ar');
      var ctx = tester.element(find.byKey(const Key('homeSearchBar')));
      expect(Directionality.of(ctx), TextDirection.rtl);
      expect(find.text('الرئيسية'), findsWidgets);

      await tester.tap(find.byKey(const Key('quickLanguageButton')));
      await tester.pumpAndSettle();
      ctx = tester.element(find.byKey(const Key('homeSearchBar')));
      expect(Directionality.of(ctx), TextDirection.ltr);
      expect(find.text('Home'), findsWidgets);
    });

    testWidgets('English starts LTR', (tester) async {
      await pumpApp(tester, language: 'en');
      final ctx = tester.element(find.byKey(const Key('homeSearchBar')));
      expect(Directionality.of(ctx), TextDirection.ltr);
    });
  });

  group('Theme switching', () {
    testWidgets('settings switch between dark and light themes',
        (tester) async {
      await pumpApp(tester, theme: ThemeMode.dark);
      await tester.tap(find.text('Settings').first);
      await tester.pumpAndSettle();

      var ctx = tester.element(find.byKey(const Key('themeToggle')));
      expect(Theme.of(ctx).brightness, Brightness.dark);

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);
      ctx = tester.element(find.byKey(const Key('themeToggle')));
      expect(Theme.of(ctx).brightness, Brightness.light);
    });
  });

  group('Search', () {
    testWidgets('global search finds a test offline', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('homeSearchBar')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('globalSearchField')), 'cbc');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Complete Blood Count'), findsWidgets);

      // Unknown text shows the empty state.
      await tester.enterText(
        find.byKey(const Key('globalSearchField')),
        'zzzzqqqq',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('No results.'), findsOneWidget);
    });
  });

  group('Test details and favorites', () {
    testWidgets('detail page shows sections and favorite toggles',
        (tester) async {
      await pumpApp(tester);
      await goTo(tester, '/test/cbc');
      expect(find.text('Complete Blood Count'), findsWidgets);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.byKey(const Key('favoriteButton')), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsWidgets);

      await tester.tap(find.byKey(const Key('favoriteButton')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite), findsWidgets);
    });
  });

  group('Result interpretation', () {
    testWidgets('flags a high creatinine and rejects incompatible units',
        (tester) async {
      await pumpApp(tester);
      await goTo(tester, '/interpret?test=creat');

      await tester.enterText(find.byKey(const Key('interpValueField')), '2.5');
      await tester.enterText(find.byKey(const Key('interpAgeField')), '40');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('interpretButton')));
      await tester.tap(find.byKey(const Key('interpretButton')));
      await tester.pumpAndSettle();
      expect(find.text('Above the reference interval'), findsOneWidget);

      // Incompatible unit: no silent assumption, an error is shown.
      await tester.enterText(find.byKey(const Key('interpUnitField')), 'foo');
      await tester.ensureVisible(find.byKey(const Key('interpretButton')));
      await tester.tap(find.byKey(const Key('interpretButton')));
      await tester.pumpAndSettle();
      expect(find.textContaining('not compatible'), findsOneWidget);
      expect(find.byKey(const Key('interpretationResult')), findsNothing);
    });

    testWidgets('validates empty inputs', (tester) async {
      await pumpApp(tester);
      await goTo(tester, '/interpret?test=creat');
      await tester.ensureVisible(find.byKey(const Key('interpretButton')));
      await tester.tap(find.byKey(const Key('interpretButton')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid numeric value.'), findsOneWidget);
      expect(find.text('Enter a valid age.'), findsOneWidget);
    });
  });

  group('Medical calculators', () {
    testWidgets('BMI calculator validates and computes', (tester) async {
      await pumpApp(tester);
      await goTo(tester, '/calculator/bmi');

      // Missing inputs are reported, never assumed.
      await tester.ensureVisible(find.byKey(const Key('calculateButton')));
      await tester.tap(find.byKey(const Key('calculateButton')));
      await tester.pumpAndSettle();
      expect(find.text('This field is required'), findsNWidgets(2));
      expect(find.byKey(const Key('calcResult')), findsNothing);

      await tester.enterText(find.byKey(const Key('field_weight')), '70');
      await tester.enterText(find.byKey(const Key('field_height')), '175');
      await tester.ensureVisible(find.byKey(const Key('calculateButton')));
      await tester.tap(find.byKey(const Key('calculateButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('calcResult')), findsOneWidget);
      expect(find.textContaining('22.9'), findsWidgets);
    });
  });

  group('3D tube library fallback', () {
    testWidgets('2D fallback is shown when 3D is disabled and tubes switch',
        (tester) async {
      await pumpApp(tester, enable3d: false);
      await tester.tap(find.text('Tubes').first);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tubeFallback2d')), findsOneWidget);
      expect(find.byKey(const Key('try3dButton')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('tubeInfoHeader')),
          matching: find.text('Red top'),
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byKey(const Key('tube_gold')));
      await tester.tap(find.byKey(const Key('tube_gold')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('tubeInfoHeader')),
          matching: find.text('Gold top / SST'),
        ),
        findsOneWidget,
      );
      // The rest of the app keeps working.
      expect(find.byType(AlAwniLabApp), findsOneWidget);
    });

    testWidgets('order of draw lists the six steps', (tester) async {
      await pumpApp(tester);
      await goTo(tester, '/order-of-draw');
      for (var i = 1; i <= 6; i++) {
        final step = find.byKey(Key('orderStep_$i'));
        await tester.scrollUntilVisible(step, 300);
        expect(step, findsOneWidget);
      }
    });
  });
}
