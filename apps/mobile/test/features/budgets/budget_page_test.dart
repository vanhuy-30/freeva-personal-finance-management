import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/tokens.g.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/core/widgets/progress_bar.dart';
import 'package:mobile/features/budgets/domain/budget.dart';
import 'package:mobile/features/budgets/presentation/pages/budget_page.dart';
import 'package:mobile/features/budgets/presentation/viewmodels/budget_view_model.dart';
import 'package:mobile/features/categories/domain/finance_category.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import '../../support/server_config_fixture.dart';
import '../home/fixtures.dart';

/// A budget of 21 million with three category limits, as in board MgBudget.
class _Budget extends ChangeNotifier implements BudgetViewModel {
  _Budget({this.pace, this.spent = const {}});

  /// Spent per category; empty when the month has no figures to show.
  final Map<String, int> spent;

  @override
  BigInt? spentIn(String categoryId) => switch (spent[categoryId]) {
    final value? => b(value),
    null => null,
  };

  @override
  final Pace? pace;
  @override
  bool get loaded => true;
  @override
  bool get busy => false;
  @override
  bool get isOverride => false;
  @override
  String get currency => 'VND';
  @override
  BudgetSummary get summary => budgetOf(21000000, 11340000);
  @override
  BigInt get draftLimit => b(21000000);
  @override
  List<int> get draftThresholds => const [80, 100];
  @override
  BudgetApplyTo get applyTo => BudgetApplyTo.defaultTemplate;
  @override
  List<FinanceCategory> get expenseCategories => categories;
  @override
  List<BudgetCategoryDraft> get draftLines => [
    BudgetCategoryDraft(categoryId: 'food', limitMinor: b(5000000)),
    BudgetCategoryDraft(categoryId: 'fun', limitMinor: b(2000000)),
    BudgetCategoryDraft(categoryId: 'bus', limitMinor: b(1500000)),
  ];
  @override
  Future<void> load({String? on, BudgetApplyTo? applyTo}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  setUpAll(loadTestFonts);
  tearDown(() => getIt.reset());

  Future<void> open(
    WidgetTester t, {
    Pace? pace,
    Map<String, int> spent = const {},
    bool dark = false,
    bool hidden = false,
    Size size = const Size(390, 844),
    double scale = 1,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await getIt.reset();
    registerTestServerConfig();
    getIt.registerSingleton<BudgetViewModel>(_Budget(pace: pace, spent: spent));
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const BudgetPage()),
        GoRoute(
          path: '/spending',
          builder: (_, _) => const Scaffold(body: Text('spending')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.dark : AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: BalancesHiddenScope(hidden: hidden, child: child!),
        ),
        routerConfig: router,
      ),
    );
    await t.pumpAndSettle();
  }

  const spent = {'food': 2150000, 'fun': 1800000, 'bus': 1620000};

  testWidgets('shows which category is close to its limit or over it', (
    t,
  ) async {
    await open(t, spent: spent);
    expect(find.text('Đã dùng 43%'), findsOneWidget);
    expect(find.text('Còn 2.850.000'), findsOneWidget);
    expect(find.text('Đã dùng 90%'), findsOneWidget);
    expect(find.text('Còn 200.000'), findsOneWidget);
    expect(find.text('Đã dùng 108%'), findsOneWidget);
    expect(find.text('Vượt 120.000'), findsOneWidget);
    Color? bar(int i) => t
        .widgetList<FreevaProgressBar>(find.byType(FreevaProgressBar))
        .elementAt(i)
        .color;
    final c = AppTheme.light.extension<FreevaColors>()!;
    expect(bar(0), c.roleProgress);
    expect(bar(1), FreevaPrimitive.amber500);
    expect(bar(2), c.statusDanger);
  });

  testWidgets('hidden balances cover every amount, percentages stay', (
    t,
  ) async {
    await open(
      t,
      pace: paceOf(limit: 21000000, spent: 11340000),
      spent: spent,
      hidden: true,
    );
    final handle = t.ensureSemantics();
    final amount = RegExp(r'\d{1,3}(\.\d{3})+');
    expect(find.textContaining(amount), findsNothing);
    expect(find.bySemanticsLabel(amount), findsNothing);
    expect(find.text('Còn $maskedMoney'), findsNWidgets(2));
    expect(find.text('Vượt $maskedMoney'), findsOneWidget);
    expect(find.text('Đã dùng 90%'), findsOneWidget);
    expect(find.text('Tháng này đã dùng 54%'), findsOneWidget);
    handle.dispose();

    // The limit being typed is never covered.
    await t.tap(find.text('Hạn mức tháng'));
    await t.pumpAndSettle();
    for (final key in ['7', '000']) {
      await t.tap(find.bySemanticsLabel(key).last);
      await t.pump();
    }
    expect(find.text('7.000'), findsOneWidget);
  });

  testWidgets('a limit without figures shows only the limit', (t) async {
    await open(t, spent: const {'food': 2150000});
    expect(find.byType(FreevaProgressBar), findsOneWidget);
    expect(find.text('2.000.000'), findsOneWidget);
  });

  testWidgets('dark', skip: !Platform.isMacOS, (t) async {
    await open(
      t,
      pace: paceOf(limit: 21000000, spent: 11340000),
      spent: spent,
      dark: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/budget_page_dark.png'),
    );
  });

  testWidgets('says how much is used and opens Chi tiêu tháng', (t) async {
    await open(t, pace: paceOf(limit: 21000000, spent: 11340000), spent: spent);
    expect(find.text('Tháng này đã dùng 54%'), findsOneWidget);
    expect(find.text('Còn lại'), findsNothing);
    if (Platform.isMacOS) {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/budget_page.png'),
      );
    }
    await t.tap(find.text('Xem chi tiêu'));
    await t.pumpAndSettle();
    expect(find.text('spending'), findsOneWidget);
  });

  testWidgets('a finished month has no link', (t) async {
    await open(t);
    expect(find.text('Hạn mức tháng'), findsOneWidget);
    expect(find.textContaining('Tháng này đã dùng'), findsNothing);
  });

  testWidgets('the link fits a narrow, large-text screen', (t) async {
    await open(
      t,
      pace: paceOf(limit: 21000000, spent: 11340000),
      spent: spent,
      size: const Size(320, 1400),
      scale: 2,
    );
    expect(find.text('Xem chi tiêu'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
