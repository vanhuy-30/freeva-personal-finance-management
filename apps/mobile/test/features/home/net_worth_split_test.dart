import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/home/domain/overview.dart';
import 'package:mobile/features/home/presentation/widgets/net_worth_parts.dart';

import 'fixtures.dart' show b;

void main() {
  Future<void> show(WidgetTester t, {required int debts}) async {
    t.view.physicalSize = const Size(390, 400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: NetWorthSplit(
            balance: CurrencyBalance(
              currency: 'VND',
              assetsMinor: b(10000000),
              liabilitiesMinor: b(-debts),
              minor: b(10000000 - debts),
              walletCount: 1,
            ),
            digits: 0,
            hidden: false,
            onShowAssets: () {},
            onShowDebts: () {},
          ),
        ),
      ),
    );
  }

  for (final (debts, note) in const [
    (2700000, 'Bằng 27% tài sản'),
    (10000000, 'Bằng 100% tài sản'),
    (44000000, 'Bằng 440% tài sản'),
    (100000000, 'Hơn 10 lần tài sản'),
  ]) {
    testWidgets('MOB-P6-020 debts of $debts on 10.000.000: $note', (t) async {
      await show(t, debts: debts);
      expect(find.text(note), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
