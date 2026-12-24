import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/reports/presentation/widgets/change_line.dart';

void main() {
  Future<void> show(WidgetTester t, int bps) => t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('vi'),
      localizationsDelegates: S.localizationsDelegates,
      supportedLocales: S.supportedLocales,
      home: ChangeLine(bps: bps, higherIsBetter: true, compare: 'so tháng 10'),
    ),
  );

  testWidgets('MOB-P6-022 a change that reads 0,0% says "Không đổi"', (
    t,
  ) async {
    for (final bps in [0, 4, -4]) {
      await show(t, bps);
      expect(find.text('Không đổi'), findsOneWidget);
      expect(find.byType(Icon), findsNothing);
    }
    await show(t, 5);
    expect(find.text('Không đổi'), findsNothing);
    expect(find.byType(Icon), findsOneWidget);
  });
}
