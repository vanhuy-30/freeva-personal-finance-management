import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations_vi.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/features/budgets/domain/budget.dart';
import 'package:mobile/features/debts/presentation/viewmodels/debt_view_model.dart';
import 'package:mobile/features/home/presentation/pages/notifications_page.dart';
import 'package:mobile/features/notifications/domain/notification_models.dart';
import 'package:mobile/features/notifications/presentation/inbox_row.dart';
import 'package:mobile/features/notifications/presentation/viewmodels/notification_view_model.dart';
import 'package:mobile/features/recurring/presentation/viewmodels/recurring_view_model.dart';
import 'package:mobile/features/transactions/domain/transaction_use_cases.dart';
import 'package:mobile/features/wallets/domain/wallet.dart';
import 'package:mobile/features/wallets/presentation/viewmodels/wallet_view_model.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import '../debts/debt_stub.dart' show FakeDebtUseCases;
import '../home/fixtures.dart' show b, wallet;
import '../recurring/recurring_stub.dart' show FakeRecurringUseCases, rule;
import '../settings/g1_harness.dart';
import '../wallets/d1_stub.dart' show StubWalletViewModel;
import 'fake_notification_view_model.dart';

// Golden update (macOS): flutter test --update-goldens test/features/notifications/inbox_page_test.dart
final _today = DateTime(2026, 11, 3, 21, 30);

InboxNotification _item(
  String id,
  NotificationKind kind,
  String key, {
  required DateTime at,
  Map<String, Object> params = const {},
  bool read = false,
}) => InboxNotification(
  id: id,
  kind: kind,
  titleKey: key,
  bodyKey: '${key}_body',
  params: params,
  createdAt: at,
  readAt: read ? at : null,
);

/// The rows of board N.7, without the sign-in one the server does not create.
List<InboxNotification> _board({bool read = false}) => [
  _item(
    'log',
    NotificationKind.dailyLog,
    'daily_log',
    at: DateTime(2026, 11, 3, 21),
    read: read,
  ),
  _item(
    'power',
    NotificationKind.recurring,
    'bill_due',
    at: DateTime(2026, 11, 3, 8),
    params: const {'ruleId': 'power', 'dueDate': '2026-11-05', 'days': 2},
    read: read,
  ),
  _item(
    'due',
    NotificationKind.card,
    'card_due',
    at: DateTime(2026, 11, 2, 8),
    params: const {'accountId': 'main', 'days': 23},
    read: true,
  ),
  _item(
    'ha',
    NotificationKind.debt,
    'debt_overdue',
    at: DateTime(2026, 11, 2, 8),
    params: const {
      'debtId': 'ha',
      'direction': 'lent',
      'dueDate': '2026-10-01',
      'days': 32,
    },
    read: true,
  ),
  _item(
    'budget',
    NotificationKind.budget,
    'budget_threshold',
    at: DateTime(2026, 10, 29, 9),
    params: const {'threshold': 100, 'periodFrom': '2026-10-01'},
    read: true,
  ),
  _item(
    'limit',
    NotificationKind.card,
    'card_near_limit',
    at: DateTime(2026, 10, 25, 9),
    params: const {'accountId': 'main', 'threshold': 90},
    read: true,
  ),
];

Wallet _card({BigInt? remaining}) => Wallet(
  id: 'main',
  createdAt: DateTime.utc(2026),
  draft: WalletDraft(
    name: 'Thẻ chính',
    type: WalletType.credit,
    currency: 'VND',
    initialBalance: BigInt.zero,
    creditLimit: b(20000000),
    closeDay: 10,
    dueDay: 25,
  ),
  balance: b(-18000000),
  version: 1,
  sortOrder: 0,
  archived: false,
  statement: CardStatement(
    dueOn: DateTime(2026, 11, 25),
    nextDueOn: DateTime(2026, 12, 25),
    remaining: remaining ?? b(10400000),
  ),
);

final _power = rule(
  'power',
  'Tiền điện',
  mode: 'remind',
  amount: 850000,
  next: '2026-11-05',
  amountKind: 'estimated',
);

final _budget = BudgetSummary(
  id: 'b',
  currencyCode: 'VND',
  limitMinor: b(16500000),
  spentMinor: b(16640000),
  remainingMinor: b(-140000),
  percentBps: 10085,
  status: BudgetStatus.over,
  alertThresholds: const [80, 100],
  crossedThresholds: const [80, 100],
  categories: const [],
  period: const BudgetPeriod(
    from: '2026-10-01',
    to: '2026-10-31',
    timezone: 'Asia/Ho_Chi_Minh',
    fiscalMonthStartDay: 1,
  ),
  applyTo: BudgetApplyTo.defaultTemplate,
  isOverride: false,
  version: 1,
);

class _NoTransactions extends Fake implements TransactionUseCases {}

void main() {
  late G1 g;
  late FakeNotificationViewModel model;

  setUpAll(loadTestFonts);
  tearDown(() => getIt.reset());

  Future<void> pump(
    WidgetTester t, {
    List<InboxNotification>? items,
    bool details = true,
    bool dark = false,
  }) async {
    t.view.physicalSize = const Size(390, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    g = (await t.runAsync(G1.create))!;
    addTearDown(g.dispose);
    model = FakeNotificationViewModel()
      ..items = items ?? _board()
      ..budgets['2026-10-01'] = _budget;
    getIt.registerSingleton<NotificationViewModel>(model);
    if (details) {
      final wallets = StubWalletViewModel(
        wallets: [_card(), wallet('vcb', 'Vietcombank', balance: 17288000)],
        today: _today,
      );
      getIt
        ..registerSingleton<WalletViewModel>(wallets)
        ..registerSingleton<DebtViewModel>(
          DebtViewModel(FakeDebtUseCases(), wallets, g.profile, g.auth),
        )
        ..registerSingleton<RecurringViewModel>(
          RecurringViewModel(
            FakeRecurringUseCases(rules: [_power]),
            g.auth,
            wallets,
            g.profile,
            _NoTransactions(),
          ),
        );
    }
    await t.pumpWidget(
      g.app(
        NotificationsPage(today: _today),
        dark: dark,
        routes: [
          GoRoute(
            path: '/record',
            builder: (_, state) =>
                Scaffold(body: Text('RECORD ${state.uri.query}')),
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('groups by day, with names and amounts', (t) async {
    await pump(t);
    for (final text in [
      'HÔM NAY',
      'HÔM QUA',
      'TRƯỚC ĐÓ',
      'Tiền điện đến hạn 05/11',
      'Khoảng 850.000 · còn 2 ngày',
      'Thẻ chính sắp đến hạn',
      'Phải trả 10.400.000 trước 25/11.',
      'Hà quá hạn trả',
      'Còn nợ bạn 500.000 · hạn 01/10',
      'Ngân sách tháng 10 đã chạm 100%',
      'Đã chi 16.640.000 trên 16.500.000.',
      'Thẻ chính sắp chạm hạn mức',
      'Đã dùng 90% hạn mức.',
      '21:00',
      '29/10',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.bySemanticsLabel(RegExp('Chưa đọc')), findsNWidgets(2));
  });

  testWidgets('what cannot be looked up keeps the plain sentence', (t) async {
    await pump(t, details: false);
    expect(find.text('Thẻ sắp đến hạn'), findsOneWidget);
    expect(find.text('Thẻ đến hạn trong 23 ngày.'), findsOneWidget);
    expect(find.text('Khoản cho mượn quá hạn'), findsOneWidget);
    expect(find.text('Hóa đơn sắp đến hạn'), findsOneWidget);
    expect(find.text('Ghi đã trả'), findsNothing);
  });

  testWidgets('mark as read shows only while something is unread', (t) async {
    await pump(t);
    await t.tap(find.text('Đánh dấu đã đọc'));
    expect(model.markedAll, 1);
    model
      ..items = _board(read: true)
      ..notify();
    await t.pump();
    expect(find.text('Đánh dấu đã đọc'), findsNothing);
  });

  testWidgets('Ghi chi opens the composer and reads the reminder', (t) async {
    await pump(t);
    await t.tap(find.text('Ghi chi'));
    await t.pumpAndSettle();
    expect(model.readIds, ['log']);
    expect(find.text('RECORD type=expense'), findsOneWidget);
  });

  testWidgets('Ghi đã trả opens the paid sheet over the inbox', (t) async {
    await pump(t);
    await t.tap(find.text('Ghi đã trả'));
    await t.pumpAndSettle();
    expect(model.readIds, ['power']);
    expect(find.textContaining('Đã trả Tiền điện'), findsOneWidget);
  });

  testWidgets('the gear and the empty state lead to the settings', (t) async {
    await pump(t, items: const []);
    expect(find.byTooltip('Cài đặt thông báo'), findsOneWidget);
    await t.tap(find.text('Chọn thông báo muốn nhận'));
    await t.pumpAndSettle();
    expect(find.text('PAGE /me/notifications'), findsOneWidget);
  });

  test('hiding balances masks every amount', () {
    final lookup = InboxLookup(
      wallets: [_card()],
      rules: [_power],
      budgets: {'2026-10-01': _budget},
      hidden: true,
    );
    final items = _board();
    String body(int index) =>
        inboxRow(SVi(), items[index], lookup, _today).body;
    expect(body(1), 'Khoảng $maskedMoney · còn 2 ngày');
    expect(body(2), 'Phải trả $maskedMoney trước 25/11.');
    expect(body(4), 'Đã chi $maskedMoney trên $maskedMoney.');
  });

  test('a budget reminder is red only from 100%', () {
    InboxTone tone(int threshold) => inboxRow(
      SVi(),
      _item(
        'b',
        NotificationKind.budget,
        'budget_threshold',
        at: _today,
        params: {'threshold': threshold, 'periodFrom': '2026-10-01'},
      ),
      const InboxLookup(),
      _today,
    ).tone;
    expect(tone(80), InboxTone.amber);
    expect(tone(100), InboxTone.red);
  });

  test('a paid statement and a paid bill say so without a button', () {
    final items = _board();
    final paid = InboxLookup(wallets: [_card(remaining: BigInt.zero)]);
    expect(
      inboxRow(SVi(), items[2], paid, _today).body,
      'Đã trả kỳ đến hạn 25/11.',
    );
    final moved = InboxLookup(
      rules: [_power.copyWith(nextExecutionDate: '2026-12-05')],
    );
    final row = inboxRow(SVi(), items[1], moved, _today);
    expect(row.body, 'Khoảng 850.000 · hạn 05/11');
    expect(row.action, isNull);
  });

  test('yesterday’s daily reminder has no button', () {
    final old = _item(
      'old',
      NotificationKind.dailyLog,
      'daily_log',
      at: DateTime(2026, 11, 2, 21),
    );
    expect(inboxRow(SVi(), old, const InboxLookup(), _today).action, isNull);
  });

  test('an automatic rule is named once the reminder carries its id', () {
    final item = _item(
      'run',
      NotificationKind.recurring,
      'recurring_soon',
      at: _today,
      params: const {'ruleId': 'power', 'executionDate': '2026-11-04'},
    );
    final row = inboxRow(SVi(), item, InboxLookup(rules: [_power]), _today);
    expect(row.title, 'Tiền điện sắp chạy');
    expect(row.body, '850.000 · chạy ngày 04/11');
    expect(
      inboxRow(SVi(), item, const InboxLookup(), _today).body,
      'Một giao dịch định kỳ chạy vào 04/11.',
    );
  });

  testWidgets('golden', skip: !Platform.isMacOS, (t) async {
    await pump(t);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/inbox.png'),
    );
  });

  testWidgets('golden dark', skip: !Platform.isMacOS, (t) async {
    await pump(t, dark: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/inbox_dark.png'),
    );
  });

  testWidgets('golden empty', skip: !Platform.isMacOS, (t) async {
    await pump(t, items: const []);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/inbox_empty.png'),
    );
  });
}
