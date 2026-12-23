import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import 'home_test_app.dart';

// Rendered on macOS only (see core_widgets_golden_test.dart).
// Update: flutter test --update-goldens test/features/home/home_golden_test.dart
void main() {
  setUpAll(loadTestFonts);
  tearDown(() => getIt.reset());

  const cases = {
    'ready': false,
    'ready_dark': true,
    'hidden': false,
    'multi': false,
    'debt': false,
    'newMonth': false,
    'newMonth_dark': true,
    'loading': false,
    'offline': false,
    'error': false,
    'firstRun': false,
    'firstRun_dark': true,
    'firstRunWallets': false,
    'pin': false,
  };
  for (final MapEntry(key: name, value: dark) in cases.entries) {
    testWidgets('overview $name', skip: !Platform.isMacOS, (tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final state = name.replaceAll('_dark', '');
      await tester.pumpWidget(
        await homeApp(homeState(state), dark: dark, goals: homeGoals(state)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/overview_$name.png'),
      );
    });
  }

  for (final assets in [true, false]) {
    testWidgets(
      'overview parts ${assets ? 'assets' : 'debts'}',
      skip: !Platform.isMacOS,
      (tester) async {
        tester.view.physicalSize = const Size(390, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          await homeApp(homeState('ready'), goals: homeGoals('ready')),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text(assets ? 'Có' : 'Nợ'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/overview_parts_${assets ? 'assets' : 'debts'}.png',
          ),
        );
      },
    );
  }

  // A1 · 7c: "Xem tất cả" over the first-run Overview.
  testWidgets('first run steps', skip: !Platform.isMacOS, (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(await homeApp(homeState('firstRun')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Xem tất cả'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/first_run_steps.png'),
    );
  });

  // B · 1d: the second row of quick actions, opened from the chip.
  testWidgets('overview quick open', skip: !Platform.isMacOS, (tester) async {
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final model = homeState('ready');
    await tester.pumpWidget(await homeApp(model, goals: homeGoals('ready')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.bySemanticsLabel('Xem thêm'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(model.quickActionsExpanded, isTrue);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/overview_quick_open.png'),
    );
  });
}
