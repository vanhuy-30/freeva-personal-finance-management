import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/budgets/domain/budget.dart';
import 'package:mobile/features/budgets/presentation/pages/budget_page.dart';
import 'package:mobile/features/budgets/presentation/viewmodels/budget_view_model.dart';
import 'package:mobile/features/categories/domain/finance_category.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import '../../support/server_config_fixture.dart';
import '../home/fixtures.dart';

/// A budget of 21 million with three category limits, as in board MgBudget.
class _Budget extends ChangeNotifier implements BudgetViewModel {
  _Budget({this.pace});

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
    Size size = const Size(390, 844),
    double scale = 1,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await getIt.reset();
    registerTestServerConfig();
    getIt.registerSingleton<BudgetViewModel>(_Budget(pace: pace));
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
        theme: AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: child!,
        ),
        routerConfig: router,
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('says how much is used and opens Chi tiêu tháng', (t) async {
    await open(t, pace: paceOf(limit: 21000000, spent: 11340000));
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
      size: const Size(320, 1400),
      scale: 2,
    );
    expect(find.text('Xem chi tiêu'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
