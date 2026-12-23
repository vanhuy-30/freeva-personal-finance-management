import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/money/money_input_formatter.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/money_key_accessory.dart';

void main() {
  late TextEditingController controller;
  var changes = 0;

  setUp(() {
    controller = TextEditingController();
    changes = 0;
  });

  Future<void> pump(WidgetTester tester, {int digits = 0}) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('vi'),
        supportedLocales: S.supportedLocales,
        localizationsDelegates: S.localizationsDelegates,
        builder: (context, child) => MoneyKeyAccessory(child: child!),
        home: Scaffold(
          body: Column(
            children: [
              TextField(
                key: const Key('money'),
                controller: controller,
                keyboardType: TextInputType.number,
                onChanged: (_) => changes++,
                inputFormatters: [
                  MoneyInputFormatter(minorDigits: digits, locale: 'vi'),
                ],
              ),
              TextField(
                key: const Key('quantity'),
                inputFormatters: [
                  MoneyInputFormatter(minorDigits: 8, locale: 'vi'),
                ],
              ),
              const TextField(key: Key('plain')),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> focus(WidgetTester tester, String key) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('the key shows for an amount field and adds three zeros', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('000'), findsNothing);
    await focus(tester, 'money');
    expect(find.text('000'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('money')), '24');
    await tester.tap(find.text('000'));
    await tester.pumpAndSettle();
    expect(controller.text, '24.000');
    expect(changes, greaterThan(1));
    await tester.tap(find.text('000'));
    await tester.pumpAndSettle();
    expect(controller.text, '24.000.000');
  });

  testWidgets('nothing to multiply, or already in the cents: no change', (
    tester,
  ) async {
    await pump(tester, digits: 2);
    await focus(tester, 'money');
    await tester.tap(find.text('000'));
    await tester.pump();
    expect(controller.text, '');
    await tester.enterText(find.byKey(const Key('money')), '0');
    await tester.tap(find.text('000'));
    await tester.pump();
    expect(controller.text, '0');
    await tester.enterText(find.byKey(const Key('money')), '5,1');
    await tester.tap(find.text('000'));
    await tester.pump();
    expect(controller.text, '5,1');
  });

  testWidgets('quantities and plain fields have no key', (tester) async {
    await pump(tester);
    await focus(tester, 'quantity');
    expect(find.text('000'), findsNothing);
    await tester.tap(find.byKey(const Key('plain')));
    await tester.pumpAndSettle();
    expect(find.text('000'), findsNothing);
  });

  testWidgets('pressing the key keeps the field focused', (tester) async {
    await pump(tester);
    await focus(tester, 'money');
    await tester.enterText(find.byKey(const Key('money')), '7');
    await tester.tap(find.text('000'));
    await tester.pumpAndSettle();
    expect(find.text('000'), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.hasFocus, isTrue);
  });
}
