import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/generated/app_localizations_en.dart';
import 'package:mobile/core/l10n/generated/app_localizations_vi.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/budgets/domain/budget_use_cases.dart';
import 'package:mobile/features/home/presentation/widgets/overview_header.dart';
import 'package:mobile/features/notifications/domain/notification_models.dart';
import 'package:mobile/features/notifications/domain/notification_route.dart';
import 'package:mobile/features/notifications/domain/notification_use_cases.dart';
import 'package:mobile/features/notifications/domain/push_registrar.dart';
import 'package:mobile/features/notifications/presentation/notification_copy.dart';
import 'package:mobile/features/notifications/presentation/viewmodels/notification_view_model.dart';

import '../../support/server_config_fixture.dart';
import '../auth/fakes.dart';
import '../home/home_fakes.dart' show FakeProfileViewModel;
import 'fake_notification_view_model.dart';

InboxNotification _item(
  NotificationKind kind, {
  String key = 'budget_threshold',
  Map<String, Object> params = const {},
  DateTime? readAt,
}) => InboxNotification(
  id: 'n1',
  kind: kind,
  titleKey: key,
  bodyKey: '${key}_body',
  params: params,
  createdAt: DateTime.utc(2026, 12, 24),
  readAt: readAt,
);

class _Cases extends Fake implements NotificationUseCases {
  List<InboxNotification> inbox = const [];
  int evaluated = 0;

  @override
  Future<Either<AuthFailure, int>> evaluate() async {
    evaluated++;
    return right(0);
  }

  @override
  Future<Either<AuthFailure, List<InboxNotification>>> list() async =>
      right(inbox);
}

class _Push extends Fake implements PushRegistrar {}

class _Budgets extends Fake implements BudgetUseCases {}

void main() {
  setUpAll(initializeDateFormatting);

  group('where a notification leads', () {
    String? route(
      NotificationKind kind, {
      Map<String, Object> params = const {},
      String today = '2026-12-24',
    }) => routeForNotification(
      _item(kind, params: params),
      today: DateTime.parse(today),
    );
    const december = {'threshold': 80, 'periodFrom': '2026-12-01'};

    test('a budget still running: what was spent this month', () {
      expect(route(NotificationKind.budget, params: december), '/spending');
      expect(
        route(NotificationKind.budget, params: december, today: '2026-12-31'),
        '/spending',
      );
    });

    test('a budget read after its month: the budget of that month', () {
      expect(
        route(NotificationKind.budget, params: december, today: '2027-01-01'),
        '/budgets?on=2026-12-01',
      );
    });

    test('the card, the debt, the recurring list', () {
      expect(
        route(NotificationKind.card, params: const {'accountId': 'visa'}),
        '/wallets/visa',
      );
      expect(
        route(NotificationKind.debt, params: const {'debtId': 'tuan'}),
        '/me/debts/tuan',
      );
      expect(route(NotificationKind.recurring), '/me/recurring');
    });

    test('without details, the screen it belongs to', () {
      expect(route(NotificationKind.budget), '/spending');
      expect(route(NotificationKind.card), '/wallets');
      expect(route(NotificationKind.debt), '/me/debts');
    });
  });

  test('a budget line names its month', () {
    final item = _item(
      NotificationKind.budget,
      params: const {'threshold': 80, 'periodFrom': '2026-12-01'},
    );
    expect(inboxTitle(SVi(), item), 'Ngân sách tháng 12 đã chạm 80%');
    expect(inboxTitle(SEn(), item), 'December budget reached 80%');
    expect(inboxBody(SVi(), item), isNot(contains('tháng này')));
  });

  test('a bill line says when it is due', () {
    final due = _item(
      NotificationKind.recurring,
      key: 'bill_due',
      params: const {'ruleId': 'r1', 'days': 2},
    );
    expect(inboxTitle(SVi(), due), 'Hóa đơn sắp đến hạn');
    expect(inboxBody(SVi(), due), 'Đến hạn trong 2 ngày.');
    final late = _item(
      NotificationKind.recurring,
      key: 'bill_overdue',
      params: const {'ruleId': 'r1', 'days': 3},
    );
    expect(inboxTitle(SVi(), late), 'Hóa đơn quá hạn');
    expect(inboxBody(SVi(), late), 'Đã quá hạn 3 ngày.');
  });

  test('unlocking the app looks for unread notifications', () async {
    final auth = DefaultAuthViewModel(
      DefaultAuthUseCases(
        AuthRepositoryImpl(
          FakeApi(),
          MemoryVault(),
          FakeBiometrics(),
          testServerConfigModel(),
        ),
        testServerConfigModel(),
      ),
    )..stage = AuthStage.locked;
    final cases = _Cases()..inbox = [_item(NotificationKind.budget)];
    final model = DefaultNotificationViewModel(
      cases,
      auth,
      FakeProfileViewModel(),
      _Push(),
      _Budgets(),
    );
    expect(model.hasUnread, isFalse);
    auth.stage = AuthStage.unlocked;
    auth.clearMessage();
    await pumpEventQueue();
    expect(cases.evaluated, 1);
    expect(model.hasUnread, isTrue);
    expect(model.busy, isFalse);

    cases.inbox = [
      _item(NotificationKind.budget, readAt: DateTime.utc(2026, 12, 24)),
    ];
    await model.evaluateQuietly();
    expect(model.hasUnread, isFalse);
  });

  testWidgets('the bell on Tổng quan marks unread notifications', (t) async {
    addTearDown(getIt.reset);
    final model = FakeNotificationViewModel();
    getIt.registerSingleton<NotificationViewModel>(model);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: OverviewHeader(name: 'Minh', today: DateTime(2026, 12, 24)),
        ),
      ),
    );
    expect(find.byTooltip('Thông báo'), findsOneWidget);
    model
      ..items = [_item(NotificationKind.budget)]
      ..notify();
    await t.pump();
    expect(find.byTooltip('Thông báo, có tin chưa đọc'), findsOneWidget);
  });
}
