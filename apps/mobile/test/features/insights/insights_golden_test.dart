import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/features/insights/presentation/viewmodels/insights_view_model.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import '../home/fixtures.dart';
import '../home/home_fakes.dart';
import '../home/home_test_app.dart';
import 'insights_fakes.dart';

/// Board S.1 InsHome: the PA 3 Overview (10/11) with the "Đáng chú ý" card
/// under the tiles.
StubHomeViewModel boardHome() =>
    StubHomeViewModel(data: pa3Overview())
      ..today = DateTime(2026, 11, 10, 9, 30);

// Board S.1 InsHome (Overview card). macOS only.
// Update: flutter test --update-goldens test/features/insights/insights_golden_test.dart
void main() {
  setUpAll(loadTestFonts);
  tearDown(() => getIt.reset());

  for (final dark in [false, true]) {
    final name = dark ? 's1_ins_home_dark' : 's1_ins_home';
    testWidgets('S.1 $name', skip: !Platform.isMacOS, (t) async {
      t.view.physicalSize = const Size(390, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final app = await homeApp(boardHome(), dark: dark, goals: pa3Goals());
      getIt.registerSingleton<InsightsViewModel>(StubInsightsViewModel());
      await t.pumpWidget(app);
      await t.pump(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 300));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
