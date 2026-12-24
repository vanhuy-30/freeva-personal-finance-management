import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/categories/domain/finance_category.dart';
import 'package:mobile/features/transactions/domain/transaction.dart';
import 'package:mobile/features/transactions/presentation/viewmodels/transaction_composer.dart';
import 'package:mobile/features/wallets/domain/wallet.dart';

import '../home/fixtures.dart' show wallet;
import 'c1_stub.dart';

class _Model extends StubTransactionViewModel {
  _Model() {
    wallets = [wallet('vnd', 'VCB'), wallet('usd', 'Đô', currency: 'USD')];
    currencies = const [WalletCurrency('VND', 0), WalletCurrency('USD', 2)];
    categories = const [
      FinanceCategory(
        id: 'food',
        name: 'Ăn uống',
        parentId: null,
        kind: CategoryKind.expense,
      ),
      FinanceCategory(
        id: 'salary',
        name: 'Lương',
        parentId: null,
        kind: CategoryKind.income,
      ),
      FinanceCategory(id: 'misc', name: 'Khác', parentId: null),
    ];
    recentCategories = categories;
  }
  @override
  String? preferredAccountId() => 'vnd';
  int ids = 0;
  @override
  String newClientId() => 'id-${ids++}';
}

void main() {
  test('keypad types minor units, 000, backspace and a 13-digit cap', () {
    final c = TransactionComposer(_Model());
    c.typeKeys('000');
    expect(c.amount, BigInt.zero);
    c
      ..typeKeys('6')
      ..typeKeys('5')
      ..typeKeys('000');
    expect(c.amount, BigInt.from(65000));
    c.backspace();
    expect(c.amount, BigInt.from(6500));
    for (var i = 0; i < 20; i++) {
      c.typeKeys('9');
    }
    expect(c.amount.toString().length, TransactionComposer.maxDigits);
  });

  test('a wallet with cents types whole units and a comma (2-0-0 is 200)', () {
    final c = TransactionComposer(_Model())..accountId = 'usd';
    c
      ..typeKeys('2')
      ..typeKeys('0')
      ..typeKeys('0');
    expect(c.amount, BigInt.from(20000));
    c
      ..typeKeys(',')
      ..typeKeys('5');
    expect(c.amount, BigInt.from(20050));
    expect(c.amountText('vi'), '200,5');
    c.backspace();
    expect(c.amountText('vi'), '200,');
  });

  test('a cents wallet starts at 0,00 and 1,25 is 125 cents', () {
    final c = TransactionComposer(_Model())..accountId = 'usd';
    expect(c.amountText('vi'), '0,00');
    c.typeKeys('1');
    c.typeKeys(',');
    c.typeKeys('2');
    c.typeKeys('5');
    expect(c.amount, BigInt.from(125));
  });

  test('MOB-P6-022 no category is picked for the user, and the quick ones '
      'fit the type', () {
    final m = _Model();
    m.recentCategories = [
      m.categories.firstWhere((c) => c.id == 'salary'),
      ...m.categories.where((c) => c.id != 'salary'),
    ];
    final c = TransactionComposer(m);
    expect(c.type, TransactionType.expense);
    expect(c.categoryId, isNull);
    m.notifyListeners();
    expect(c.categoryId, isNull);
    expect(c.quick.map((q) => q.id), isNot(contains('salary')));
  });

  test('switching to income drops an expense-only category', () {
    final c = TransactionComposer(_Model())..pickCategory('food');
    c.setType(TransactionType.income);
    expect(c.categoryId, isNull);
    expect(c.fitting.map((x) => x.id), ['salary', 'misc']);
  });

  test('cross-currency transfer converts exactly with the rate', () {
    final c = TransactionComposer(
      _Model(),
      initialType: TransactionType.transfer,
    );
    c.pickCounter('usd');
    expect(c.cross, isTrue);
    c.typeKeys('2538000');
    expect(c.received, isNull);
    c.setRate('0.00004');
    expect(c.quotedAt, isNotNull);
    // 2.538.000 ₫ × 0.00004 = 101,52 USD.
    expect(c.received, BigInt.from(10152));
    c.swap();
    expect(c.accountId, 'usd');
    expect(c.counterAccountId, 'vnd');
  });

  test('a copy is new, dated today, with fresh client ids', () {
    final original = TransactionBundle(
      legs: [
        tx(
          'old',
          account: 'vnd',
          amount: -65000,
          day: '2026-09-01',
          time: '09:15',
          category: 'food',
          merchant: 'Phở',
        ),
      ],
    );
    final c = TransactionComposer(_Model(), existing: original, copy: true);
    expect(c.isNew, isTrue);
    expect(c.occurredOn, '2026-10-21');
    expect(c.occurredTime, '12:40');
    expect(c.amount, BigInt.from(65000));
    expect(c.merchant, 'Phở');
    expect(c.clientIds.first, isNot('c-old'));
  });

  test('new composer defaults occurredTime to now; edit keeps stored time', () {
    final fresh = TransactionComposer(_Model());
    expect(fresh.occurredTime, '12:40');
    final edit = TransactionComposer(
      _Model(),
      existing: TransactionBundle(
        legs: [
          tx(
            'old',
            account: 'vnd',
            amount: -1000,
            time: '09:15',
            category: 'food',
          ),
        ],
      ),
    );
    expect(edit.occurredTime, '09:15');
    edit.setWhen(date: '2026-10-20', time: null);
    expect(edit.occurredOn, '2026-10-20');
    expect(edit.occurredTime, isNull);
  });

  test('dirty tracks real changes only', () {
    final c = TransactionComposer(_Model());
    expect(c.dirty, isFalse);
    c.typeKeys('1');
    expect(c.dirty, isTrue);
    c.backspace();
    expect(c.dirty, isFalse);
  });

  test('MOB-P6-001: an expense without a category stops before the API, '
      'and picking one clears the error', () async {
    final model = _Model();
    final c = TransactionComposer(model)..typeKeys('25000');
    expect(await c.save(), isFalse);
    expect(c.invalid, isTrue);
    expect(c.missing, ComposerMissing.category);
    c.pickCategory('food');
    expect(c.invalid, isFalse);
    expect(c.missing, isNull);
  });

  test(
    'MOB-P6-001: a missing amount is reported first; typing clears it',
    () async {
      final c = TransactionComposer(_Model());
      expect(await c.save(), isFalse);
      expect(c.missing, ComposerMissing.amount);
      c.typeKeys('5');
      expect(c.missing, isNull);
      expect(c.invalid, isFalse);
    },
  );

  test('MOB-P6-001: income with no history still offers its categories, '
      'and has no store', () async {
    final model = _Model()..recentCategories = const [];
    final c = TransactionComposer(model, initialType: TransactionType.income);
    expect(c.quick.map((x) => x.id), ['salary', 'misc']);
    expect(c.hasMerchant, isFalse);
    c.setMerchant('Phở Thìn');
    c.typeKeys('5000');
    expect(await c.save(), isTrue);
    final sent = model.saved.single;
    expect(sent.merchant, isNull);
    expect(
      TransactionComposer(_Model()).hasMerchant,
      isTrue,
      reason: 'an expense keeps its store',
    );
  });
}
