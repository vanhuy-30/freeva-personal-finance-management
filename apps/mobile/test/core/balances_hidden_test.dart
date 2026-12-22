import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/core/widgets/money_display.dart';

void main() {
  Widget app(Widget child, {bool hidden = true}) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('vi'),
    localizationsDelegates: S.localizationsDelegates,
    supportedLocales: S.supportedLocales,
    home: BalancesHiddenScope(hidden: hidden, child: child),
  );
  MoneyDisplay money(MoneyTone tone, {bool? sensitive}) => MoneyDisplay(
    minor: BigInt.from(18500000),
    currency: 'VND',
    tone: tone,
    sensitive: sensitive,
  );

  testWidgets('balances and income are masked and read as hidden', (t) async {
    for (final tone in [MoneyTone.plain, MoneyTone.income]) {
      await t.pumpWidget(app(money(tone)));
      expect(find.textContaining('18.500.000'), findsNothing, reason: '$tone');
      expect(find.textContaining('••••••'), findsOneWidget);
      final label = S.of(t.element(find.byType(MoneyDisplay)));
      expect(
        find.bySemanticsLabel(label.balanceHiddenSemantics),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('18')), findsNothing);
    }
  });

  testWidgets('spending, transfers and budget figures stay readable', (
    t,
  ) async {
    for (final shown in [
      money(MoneyTone.expense),
      money(MoneyTone.transfer),
      money(MoneyTone.plain, sensitive: false),
    ]) {
      await t.pumpWidget(app(shown));
      expect(find.textContaining('18.500.000'), findsOneWidget);
    }
  });

  testWidgets('maskMoney follows the scope', (t) async {
    for (final (hidden, expected) in [(true, '••••••'), (false, '5')]) {
      await t.pumpWidget(
        app(
          Builder(builder: (context) => Text(maskMoney(context, '5'))),
          hidden: hidden,
        ),
      );
      expect(find.text(expected), findsOneWidget);
    }
  });
}
