import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/transactions/domain/transaction.dart';
import 'package:mobile/features/transactions/presentation/viewmodels/transaction_view_model.dart';
import 'package:mobile/features/wallets/domain/card_payment.dart';
import 'package:mobile/features/wallets/domain/wallet.dart';
import 'package:mobile/features/wallets/presentation/pages/wallet_detail_page.dart';

import '../home/fixtures.dart' show b, wallet;
import '../transactions/c1_stub.dart';
import 'd1_stub.dart';

void main() {
  group('MOB-P6-022 suggested amounts', () {
    List<(CardPaymentKind, int)> of({
      int debt = 1000,
      int? period,
      int? minimum,
    }) => [
      for (final item in cardPaymentChoices(
        debt: b(debt),
        period: period == null ? null : b(period),
        minimum: minimum == null ? null : b(minimum),
      ))
        (item.kind, item.amount.toInt()),
    ];

    test('this period, the minimum and all of it', () {
      expect(of(period: 600, minimum: 50), [
        (CardPaymentKind.period, 600),
        (CardPaymentKind.minimum, 50),
        (CardPaymentKind.all, 1000),
      ]);
    });

    test('leaves out what is unknown, nothing, or the same number', () {
      expect(of(), [(CardPaymentKind.all, 1000)]);
      expect(of(period: 1000, minimum: 0), [(CardPaymentKind.all, 1000)]);
      expect(of(period: 50, minimum: 50), [
        (CardPaymentKind.period, 50),
        (CardPaymentKind.all, 1000),
      ]);
    });

    test('never more than the debt, and none without a debt', () {
      expect(of(debt: 40, minimum: 50), [(CardPaymentKind.all, 40)]);
      expect(of(debt: 0, period: 10, minimum: 5), isEmpty);
    });
  });

  group('MOB-P6-022 pay card sheet', () {
    tearDown(() => getIt.reset());

    Future<(StubTransactionViewModel, List<String>)> open(
      WidgetTester tester, {
      List<Wallet>? wallets,
    }) async {
      final pushed = <String>[];
      await d1App(
        const SizedBox(),
        model: StubWalletViewModel(
          wallets:
              wallets ??
              [
                wallet('vcb', 'Vietcombank', balance: 55700000),
                creditCard(minimum: 500000),
              ],
        ),
      );
      final router = GoRouter(
        initialLocation: '/wallets/card',
        routes: [
          GoRoute(
            path: '/wallets/:id',
            builder: (_, state) =>
                WalletDetailPage(walletId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/record',
            builder: (_, state) {
              pushed.add(state.uri.toString());
              return const Text('record');
            },
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('vi'),
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Trả thẻ'));
      await tester.pumpAndSettle();
      return (
        getIt<TransactionViewModel>() as StubTransactionViewModel,
        pushed,
      );
    }

    testWidgets('a suggested amount is saved as a transfer into the card', (
      tester,
    ) async {
      final (model, pushed) = await open(tester);
      expect(find.text('Tối thiểu 500.000'), findsOneWidget);
      await tester.tap(find.text('Tất cả 11.450.000'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      expect(pushed, isEmpty);
      final draft = model.saved.single;
      expect(draft.type, TransactionType.transfer);
      expect(draft.accountId, 'vcb');
      expect(draft.counterAccountId, 'card');
      expect(draft.magnitude, b(11450000));
      expect(draft.clientIds.toSet(), hasLength(2));
      expect(draft.occurredOn, '2026-10-21');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('nothing is filled in before the user picks', (tester) async {
      final (model, _) = await open(tester);
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      expect(model.saved, isEmpty);
    });

    testWidgets('without a wallet in the card currency the full transfer '
        'form opens', (tester) async {
      final (_, pushed) = await open(tester, wallets: [creditCard()]);
      expect(pushed, ['/record?type=transfer&to=card']);
    });
  });
}
