import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/features/calendar/presentation/pages/calendar_page.dart';
import 'package:mobile/features/calendar/presentation/viewmodels/calendar_view_model.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import '../recurring/recurring_stub.dart';
import 'calendar_fakes.dart';

// macOS only (see core_widgets_golden_test.dart). Board CurCalendar. Update:
// flutter test --update-goldens test/features/calendar/calendar_golden_test.dart
void main() {
  setUpAll(loadTestFonts);
  tearDown(() => getIt.reset());

  for (final (name, dark, scale, size) in const [
    ('month', false, 1.0, Size(390, 1040)),
    ('month_dark', true, 1.0, Size(390, 1040)),
    ('month_small_large_text', false, 1.3, Size(320, 1200)),
  ]) {
    testWidgets(name, skip: !Platform.isMacOS, (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final h = (await t.runAsync(
        () => recurringApp(const CalendarPage(), dark: dark, scale: scale),
      ))!;
      getIt.registerSingleton<CalendarViewModel>(FakeCalendar(novemberMonth()));
      await h.model.load();
      await t.pumpWidget(h.app);
      h.router.push('/page');
      await t.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/calendar_$name.png'),
      );
    });
  }
}
