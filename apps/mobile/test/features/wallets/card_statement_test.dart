import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/installments/domain/card_installment.dart';
import 'package:mobile/features/wallets/domain/credit_card_status.dart';
import 'package:mobile/features/wallets/domain/wallet.dart';
import 'package:mobile/features/wallets/presentation/widgets/detail/credit_info_card.dart';
import 'package:mobile/features/wallets/presentation/widgets/detail/credit_period_card.dart';

import '../../support/server_config_fixture.dart';

BigInt b(int v) => BigInt.from(v);

/// Closes on the 5th, due on the 25th; [remaining] of the 05/12 statement.
Wallet card({int? remaining = 0, int balance = -3000000}) => Wallet(
  id: 'card',
  createdAt: DateTime.utc(2026, 1, 1),
  draft: WalletDraft(
    name: 'Visa',
    type: WalletType.credit,
    currency: 'VND',
    initialBalance: BigInt.zero,
    closeDay: 5,
    dueDay: 25,
  ),
  balance: b(balance),
  version: 1,
  sortOrder: 0,
  archived: false,
  openedOn: '2026-01-01',
  statement: remaining == null
      ? null
      : CardStatement(
          dueOn: DateTime(2026, 12, 25),
          nextDueOn: DateTime(2027, 1, 25),
          remaining: b(remaining),
        ),
);

void main() {
  final eve = DateTime(2026, 12, 24);
  setUp(() async {
    await getIt.reset();
    registerTestServerConfig();
  });

  test('a paid statement points at the next one, not at tomorrow', () {
    final status = CreditCardStatus.of(card(), eve);
    expect(status.paid, isTrue);
    expect(status.nextDue, DateTime(2027, 1, 25));
    expect(status.dueWithin(eve, 7), isFalse);
  });

  test('what is left of the statement is due, then late', () {
    final status = CreditCardStatus.of(card(remaining: 700000), eve);
    expect(status.paid, isFalse);
    expect(status.daysUntilDue(eve), 1);
    expect(status.dueWithin(eve, 7), isTrue);
    expect(status.overdue(eve), isFalse);
    expect(status.overdue(DateTime(2026, 12, 28)), isTrue);
    expect(
      closedStatementDue(card(remaining: 700000), status.nextDue!),
      b(700000),
    );
  });

  test('without both days the due day alone is used', () {
    final status = CreditCardStatus.of(card(remaining: null), eve);
    expect(status.paid, isFalse);
    expect(status.nextDue, DateTime(2026, 12, 25));
    expect(
      CreditCardStatus.of(
        card(remaining: null, balance: 0),
        eve,
      ).dueWithin(eve, 7),
      isFalse,
    );
  });

  test('the billed amount already holds this period\'s installment', () {
    CardPeriodDue due(int billed) => CardPeriodDue.of(
      dueOn: DateTime(2026, 12, 25),
      debtMinor: b(3000000),
      laterMinor: b(1000000),
      installmentMinor: b(500000),
      billedMinor: b(billed),
    );
    final open = due(700000);
    expect(
      (open.amountMinor, open.installmentMinor, open.nextPeriodMinor),
      (b(700000), b(500000), b(1300000)),
    );
    final paid = due(0);
    expect(
      (paid.paid, paid.amountMinor, paid.installmentMinor),
      (true, BigInt.zero, BigInt.zero),
    );
    expect(paid.nextPeriodMinor, b(2000000));
  });

  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('vi'),
      localizationsDelegates: S.localizationsDelegates,
      supportedLocales: S.supportedLocales,
      home: Scaffold(body: child),
    ),
  );

  Widget info(Wallet wallet, DateTime today) => CreditInfoCard(
    card: CreditCardStatus.of(wallet, today),
    today: today,
    minorDigits: 0,
  );

  testWidgets('the card says paid, due or late', (tester) async {
    await show(tester, info(card(), eve));
    expect(find.text('Đã trả kỳ này'), findsOneWidget);
    expect(find.text('Kỳ sau đến hạn'), findsOneWidget);
    expect(find.text('25/01'), findsOneWidget);
    expect(find.text('còn 1 ngày'), findsNothing);

    await show(tester, info(card(remaining: 700000), eve));
    expect(find.text('còn 1 ngày'), findsOneWidget);
    expect(find.text('25/12'), findsOneWidget);

    await show(tester, info(card(remaining: 700000), DateTime(2026, 12, 28)));
    expect(find.text('Quá hạn'), findsOneWidget);
  });

  testWidgets('with installments a paid period shows the next due day', (
    tester,
  ) async {
    await show(
      tester,
      CreditPeriodCard(
        due: CardPeriodDue.of(
          dueOn: DateTime(2027, 1, 25),
          debtMinor: b(3000000),
          laterMinor: b(1000000),
          installmentMinor: b(500000),
          billedMinor: BigInt.zero,
        ),
        today: eve,
        minorDigits: 0,
      ),
    );
    expect(find.text('Đã trả kỳ này'), findsOneWidget);
    expect(find.text('Kỳ sau đến hạn 25/01'), findsOneWidget);
    expect(find.textContaining('Phải trả kỳ này'), findsNothing);
    expect(find.text('0'), findsNothing);
  });
}
