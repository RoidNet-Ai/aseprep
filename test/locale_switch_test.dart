import 'dart:convert';

import 'package:aseprep/app.dart';
import 'package:aseprep/core/l10n/strings.dart';
import 'package:aseprep/core/state/app_state.dart';
import 'package:aseprep/features/onboarding/onboarding_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shell pages rebuild after a language switch', (tester) async {
    SharedPreferences.setMockInitialValues({
      'progress_v1': jsonEncode({
        'onboarded': true,
        'disclaimerAccepted': true,
        'localeCode': 'en',
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
        overrides: [prefsProvider.overrideWithValue(prefs)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const CdlPrepApp()));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(milliseconds: 200));
    final table = Strings.debugTable;
    expect(find.text(table['en']!['tabSettings']!), findsWidgets);
    await container.read(progressProvider.notifier).setLocale('es');
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(table['es']!['tabSettings']!), findsWidgets);
    // The home page itself (inside the IndexedStack) must switch too.
    expect(find.text(table['es']!['homeCategories']!), findsWidgets);
    expect(find.text(table['en']!['homeCategories']!), findsNothing);
  });

  testWidgets('first-run gate sends a new user to onboarding', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
        overrides: [prefsProvider.overrideWithValue(prefs)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const CdlPrepApp()));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(OnboardingPage), findsOneWidget);
  });
}
