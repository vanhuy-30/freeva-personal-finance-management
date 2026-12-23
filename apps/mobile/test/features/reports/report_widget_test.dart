import 'package:dartz/dartz.dart';

import '../../support/server_config_fixture.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/analytics/analytics_service.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/money/money_text.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/data/authorized_api.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/budgets/domain/budget.dart';
import 'package:mobile/features/budgets/domain/budget_use_cases.dart';
import 'package:mobile/features/categories/data/category_repository_impl.dart';
import 'package:mobile/features/reports/data/report_repository_impl.dart';
import 'package:mobile/features/reports/domain/report.dart';
import 'package:mobile/features/reports/domain/report_use_cases.dart';
import 'package:mobile/features/reports/presentation/pages/report_page.dart';
import 'package:mobile/features/reports/presentation/viewmodels/report_view_model.dart';
import 'package:mobile/features/settings/data/settings_repository_impl.dart';
import 'package:mobile/features/settings/domain/settings_use_cases.dart';
import 'package:mobile/features/settings/presentation/viewmodels/settings_view_model.dart';
import 'package:mobile/features/wallets/data/wallet_repository_impl.dart';
import 'package:mobile/features/wallets/domain/wallet_repository.dart';

import '../auth/fakes.dart';
import '../home/home_fakes.dart' show FakeProfileViewModel, FakeSyncViewModel;
import '../settings/fakes.dart' show MemoryPreferences;
import '../transactions/transaction_view_model_test.dart'
    show RecordingAnalytics;

class _NoBudget implements BudgetUseCases {
  @override
  Future<Either<AuthFailure, BudgetCurrent>> current({
    String? on,
    BudgetApplyTo? applyTo,
  }) async => right(
    const BudgetCurrent(
      budget: null,
      period: BudgetPeriod(
        from: '2026-10-01',
        to: '2026-10-31',
        timezone: 'Asia/Ho_Chi_Minh',
        fiscalMonthStartDay: 1,
      ),
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late ReportTransport api;
  late DefaultAuthViewModel auth;
  late DefaultReportViewModel reports;

  setUp(() async {
    await getIt.reset();
    registerTestServerConfig();
    api = ReportTransport();
    auth =
        DefaultAuthViewModel(
            DefaultAuthUseCases(
              AuthRepositoryImpl(
                FakeApi(),
                MemoryVault(),
                FakeBiometrics(),
                testServerConfigModel(),
              ),
              testServerConfigModel(),
            ),
          )
          ..stage = AuthStage.unlocked
          ..hasPin = true
          ..ready = true;
    final wallets = WalletRepositoryImpl(api);
    final cases = DefaultReportUseCases(
      ReportRepositoryImpl(api),
      wallets,
      CategoryRepositoryImpl(api),
    );
    reports = DefaultReportViewModel(
      cases,
      auth,
      RecordingAnalytics(),
      FakeProfileViewModel(),
      FakeSyncViewModel(),
      clock: () => DateTime(2026, 10, 23),
    );
    getIt.registerSingleton<ReportViewModel>(reports);
    getIt.registerSingleton<AuthViewModel>(auth);
    getIt.registerSingleton<WalletRepository>(wallets);
    getIt.registerSingleton<AnalyticsService>(RecordingAnalytics());
    getIt.registerSingleton<BudgetUseCases>(_NoBudget());
  });

  tearDown(() async {
    reports.dispose();
    auth.dispose();
    await getIt.reset();
    registerTestServerConfig();
  });

  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget app(Widget child, {double scale = 1}) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('vi'),
    localizationsDelegates: S.localizationsDelegates,
    supportedLocales: S.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: child,
    ),
  );

  testWidgets('shows one currency at a time and rolls children into parents', (
    tester,
  ) async {
    tall(tester);
    await tester.pumpWidget(app(const ReportPage()));
    await tester.pumpAndSettle();
    expect(find.text('Tháng 10, 2026'), findsOneWidget);
    expect(find.text('So với 23 ngày đầu tháng 9'), findsOneWidget);
    expect(find.text('Ăn uống'), findsWidgets);
    expect(find.text('Cà phê'), findsNothing);
    expect(find.textContaining('1.000.000'), findsWidgets);
    expect(find.textContaining('1.050'), findsNothing);
    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();
    expect(find.textContaining('10,50'), findsWidgets);
    expect(find.textContaining('1.000.000'), findsNothing);
    expect(find.textContaining('1001050'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('income tab lists uncategorized income under Khác', (
    tester,
  ) async {
    tall(tester);
    await tester.pumpWidget(app(const ReportPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thu').last);
    await tester.pumpAndSettle();
    expect(find.text('Khác · 1 danh mục'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('wallet tab shows what moved through each wallet', (
    tester,
  ) async {
    tall(tester);
    await tester.pumpWidget(app(const ReportPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ví'));
    await tester.pumpAndSettle();
    expect(find.text('Tiền mặt'), findsOneWidget);
    expect(find.text('Vào\u00A0+1.000.000 · Ra\u00A0−250.000'), findsOneWidget);
    expect(find.text('Ngoại tệ'), findsNothing);
  });

  testWidgets('trend card and budget stand-in appear on a month', (
    tester,
  ) async {
    tall(tester);
    await tester.pumpWidget(app(const ReportPage()));
    await tester.pumpAndSettle();
    expect(find.text('Xu hướng chi'), findsOneWidget);
    expect(find.text('Trung bình 2 tháng: 175.000'), findsOneWidget);
    // October is still running on the 23rd: its bar is marked and says so.
    expect(find.text('T10*'), findsOneWidget);
    expect(find.text('Đang diễn ra'), findsOneWidget);
    expect(
      find.text('* Mới qua 23/31 ngày, chưa tính vào trung bình'),
      findsOneWidget,
    );
    expect(find.text('Đặt ngân sách tháng'), findsOneWidget);
  });

  testWidgets('next is disabled on the current month; previous steps back', (
    tester,
  ) async {
    tall(tester);
    await tester.pumpWidget(app(const ReportPage()));
    await tester.pumpAndSettle();
    expect(
      api.paths,
      contains('reports/cashflow?period=range&from=2026-09-01&to=2026-09-23'),
    );
    final next = find.bySemanticsLabel('Kỳ sau');
    expect(tester.getSemantics(next).flagsCollection.isEnabled.name, 'isFalse');
    await tester.tap(find.byTooltip('Kỳ trước'));
    await tester.pumpAndSettle();
    expect(api.paths, contains('reports/cashflow?period=month&on=2026-09-30'));
  });

  testWidgets('Tuỳ chọn opens the calendar and loads the picked range', (
    tester,
  ) async {
    tall(tester);
    await tester.pumpWidget(app(const ReportPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tuỳ chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    expect(reports.kind, ReportPeriodKind.month);
    await tester.tap(find.text('Tuỳ chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 ngày qua'));
    await tester.pump();
    await tester.tap(find.text('Xem khoảng này'));
    await tester.pumpAndSettle();
    expect(
      api.paths,
      contains('reports/cashflow?period=range&from=2026-10-17&to=2026-10-23'),
    );
  });

  testWidgets('hiding balances keeps report income and expense visible', (
    tester,
  ) async {
    tall(tester);
    final settings = DefaultSettingsViewModel(
      DefaultSettingsUseCases(SettingsRepositoryImpl(MemoryPreferences())),
      DefaultAuthUseCases(
        AuthRepositoryImpl(
          FakeApi(),
          MemoryVault(),
          FakeBiometrics(),
          testServerConfigModel(),
        ),
        testServerConfigModel(),
      ),
      RecordingAnalytics(),
    );
    await settings.load();
    await settings.setBalancesHidden(true);
    getIt.registerSingleton<SettingsViewModel>(settings);
    addTearDown(settings.dispose);
    await tester.pumpWidget(app(const ReportPage()));
    await tester.pumpAndSettle();
    expect(find.textContaining('••••'), findsNothing);
    expect(
      find.textContaining(formatMoneyText(BigInt.from(1000000), 0, 'vi')),
      findsWidgets,
    );
  });

  testWidgets('report page fits a narrow large-text screen', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final scale in [1.3, 2.0]) {
      await tester.pumpWidget(app(const ReportPage(), scale: scale));
      await tester.pumpAndSettle();
      expect(find.text('Báo cáo tài chính'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}

class ReportTransport implements AuthorizedApi {
  final paths = <String>[];

  /// What `reports/flow` and `reports/holdings` answer; null makes them fail.
  Map<String, dynamic>? flowJson = _flowBody;
  Map<String, dynamic>? holdingsJson = _holdingsBody;

  @override
  Future<Either<AuthFailure, Map<String, dynamic>>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    paths.add(path);
    if (path == 'reports/net-worth') {
      return right({
        'items': [
          {
            'currency': 'VND',
            'assetsMinor': '1500000',
            'liabilitiesMinor': '0',
            'netWorthMinor': '1500000',
          },
          {
            'currency': 'USD',
            'assetsMinor': '2000',
            'liabilitiesMinor': '-500',
            'netWorthMinor': '1500',
          },
        ],
      });
    }
    if (path.startsWith('reports/trend')) return right(_trend);
    if (path.startsWith('reports/flow')) {
      final body = flowJson;
      return body == null
          ? left(const AuthFailure(AuthError.unavailable))
          : right(body);
    }
    if (path.startsWith('reports/holdings')) {
      final body = holdingsJson;
      return body == null
          ? left(const AuthFailure(AuthError.unavailable))
          : right(body);
    }
    if (path.startsWith('reports/cashflow')) {
      return right({
        ..._cashflow,
        if (path.endsWith('on=2026-09-30'))
          'period': {
            ..._cashflow['period'] as Map<String, dynamic>,
            'from': '2026-09-01',
            'to': '2026-09-30',
          },
      });
    }
    if (path.startsWith('financial-accounts')) {
      return right({
        'items': [
          _wallet('cash', 'Tiền mặt', 'VND'),
          _wallet('usd', 'Ngoại tệ', 'USD'),
        ],
        'total': 2,
      });
    }
    if (path == 'profile/options') {
      return right({
        'currencies': [
          {'code': 'VND', 'minorDigits': 0},
          {'code': 'USD', 'minorDigits': 2},
        ],
        'timezones': ['Asia/Ho_Chi_Minh'],
      });
    }
    if (path == 'categories/defaults') return right({});
    if (path == 'categories/options') {
      return right({
        'colorTokens': ['color.brand.primary'],
        'iconTokens': ['food'],
      });
    }
    if (path.startsWith('categories?')) {
      return right({
        'items': [
          _category('food', 'Ăn uống'),
          _category('coffee', 'Cà phê', parentId: 'food'),
        ],
        'total': 2,
      });
    }
    return left(const AuthFailure(AuthError.unavailable));
  }
}

Map<String, dynamic> _wallet(String id, String name, String currency) => {
  'id': id,
  'createdAt': '2026-01-01T00:00:00.000Z',
  'name': name,
  'type': 'cash',
  'currencyCode': currency,
  'initialBalanceMinor': '0',
  'creditLimitMinor': null,
  'statementCloseDay': null,
  'paymentDueDay': null,
  'balanceMinor': '0',
  'version': 1,
  'sortOrder': 0,
  'archivedAt': null,
};

Map<String, dynamic> _category(String id, String name, {String? parentId}) => {
  'id': id,
  'name': name,
  'parentId': parentId,
  'clientId': '11111111-1111-4111-8111-111111111111',
  'colorToken': null,
  'iconToken': null,
  'isSystem': false,
  'archivedAt': null,
  'version': 1,
  'createdAt': '2026-01-01T00:00:00.000Z',
};

final Map<String, dynamic> _flowBody = {
  'period': {'kind': 'month', 'from': '2026-10-01', 'to': '2026-10-31'},
  'granularity': 'day',
  'buckets': [
    for (var day = 1; day <= 23; day++)
      {
        'from': '2026-10-${day.toString().padLeft(2, '0')}',
        'to': '2026-10-${day.toString().padLeft(2, '0')}',
        'totals': day == 5
            ? [
                {
                  'currency': 'VND',
                  'incomeMinor': '1000000',
                  'expenseMinor': '0',
                },
              ]
            : day == 9
            ? [
                {
                  'currency': 'VND',
                  'incomeMinor': '0',
                  'expenseMinor': '-250000',
                },
              ]
            : <Object>[],
      },
  ],
};

final Map<String, dynamic> _holdingsBody = {
  'period': {'kind': 'month', 'from': '2026-10-01', 'to': '2026-10-31'},
  'debt': [
    {
      'currency': 'VND',
      'startMinor': '5000000',
      'endMinor': '4000000',
      'changeMinor': '-1000000',
      'paidMinor': '1500000',
      'borrowedMinor': '500000',
    },
  ],
  'investments': [
    {
      'currency': 'VND',
      'startValueMinor': '10000000',
      'endValueMinor': '10400000',
      'investedMinor': '0',
      'withdrawnMinor': '0',
      'pnlMinor': '400000',
      'pnlBps': 400,
    },
  ],
  'nextLoanDue': [
    {'currency': 'VND', 'dueOn': '2026-11-05', 'amountMinor': '1200000'},
  ],
};

final Map<String, dynamic> _cashflow = {
  'period': {
    'kind': 'month',
    'from': '2026-10-01',
    'to': '2026-10-31',
    'timezone': 'Asia/Ho_Chi_Minh',
    'fiscalMonthStartDay': 1,
  },
  'totals': [
    {
      'currency': 'VND',
      'incomeMinor': '1000000',
      'expenseMinor': '-250000',
      'netMinor': '750000',
    },
    {
      'currency': 'USD',
      'incomeMinor': '1050',
      'expenseMinor': '-25',
      'netMinor': '1025',
    },
  ],
  'byCategory': [
    {
      'categoryId': null,
      'parentId': null,
      'currency': 'VND',
      'incomeMinor': '1000000',
      'expenseMinor': '0',
      'transactionCount': 1,
    },
    {
      'categoryId': 'coffee',
      'parentId': 'food',
      'currency': 'VND',
      'incomeMinor': '0',
      'expenseMinor': '-250000',
      'transactionCount': 4,
    },
    {
      'categoryId': 'coffee',
      'parentId': 'food',
      'currency': 'USD',
      'incomeMinor': '1050',
      'expenseMinor': '-25',
      'transactionCount': 2,
    },
  ],
  'walletBalances': [
    {'currency': 'VND', 'endMinor': '5000000', 'previousEndMinor': '4000000'},
  ],
  'byAccount': [
    {
      'accountId': 'cash',
      'currency': 'VND',
      'incomeMinor': '1000000',
      'expenseMinor': '-250000',
      'transferMinor': '0',
      'netMinor': '750000',
    },
    {
      'accountId': 'usd',
      'currency': 'USD',
      'incomeMinor': '1050',
      'expenseMinor': '-25',
      'transferMinor': '100',
      'netMinor': '1125',
    },
  ],
};

final Map<String, dynamic> _trend = {
  'kind': 'month',
  'buckets': [
    {
      'from': '2026-08-01',
      'to': '2026-08-31',
      'totals': [
        {'currency': 'VND', 'incomeMinor': '0', 'expenseMinor': '-250000'},
      ],
    },
    {
      'from': '2026-09-01',
      'to': '2026-09-30',
      'totals': [
        {'currency': 'VND', 'incomeMinor': '0', 'expenseMinor': '-100000'},
      ],
    },
    {
      'from': '2026-10-01',
      'to': '2026-10-31',
      'totals': [
        {
          'currency': 'VND',
          'incomeMinor': '1000000',
          'expenseMinor': '-250000',
        },
      ],
    },
  ],
};
