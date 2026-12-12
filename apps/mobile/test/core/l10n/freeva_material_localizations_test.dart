import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/freeva_material_localizations.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';

void main() {
  Future<void> pumpCalendar(WidgetTester tester, Locale locale) =>
      tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: S.supportedLocales,
          localizationsDelegates: const [
            S.delegate,
            FreevaMaterialLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: CalendarDatePicker(
              initialDate: DateTime(2027, 2, 15),
              firstDate: DateTime(2026),
              lastDate: DateTime(2030),
              onDateChanged: (_) {},
            ),
          ),
        ),
      );

  testWidgets('the calendar header starts with a capital in Vietnamese', (
    tester,
  ) async {
    await pumpCalendar(tester, const Locale('vi'));
    await tester.pumpAndSettle();
    expect(find.text('Tháng 2 năm 2027'), findsOneWidget);
    expect(find.text('tháng 2 năm 2027'), findsNothing);
  });

  testWidgets('English keeps Flutter\'s own header', (tester) async {
    await pumpCalendar(tester, const Locale('en'));
    await tester.pumpAndSettle();
    expect(find.text('February 2027'), findsOneWidget);
  });
}
