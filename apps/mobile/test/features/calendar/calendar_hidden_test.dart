import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/features/calendar/domain/calendar_month.dart';
import 'package:mobile/features/calendar/presentation/pages/calendar_page.dart';
import 'package:mobile/features/calendar/presentation/viewmodels/calendar_view_model.dart';

class _Calendar extends ChangeNotifier implements CalendarViewModel {
  @override
  CalendarMonth? month = CalendarMonth(
    month: '2026-10',
    timezone: 'Asia/Ho_Chi_Minh',
    today: '2026-10-21',
    days: [
      CalendarDay(
        date: '2026-10-20',
        transactions: [
          CalendarTransactionItem(
            id: '1',
            type: 'expense',
            amountMinor: BigInt.from(-65000),
            currencyCode: 'VND',
            categoryName: 'Ăn uống',
          ),
          CalendarTransactionItem(
            id: '2',
            type: 'income',
            amountMinor: BigInt.from(18500000),
            currencyCode: 'VND',
            categoryName: 'Lương',
          ),
        ],
        recurring: const [],
        bills: const [],
      ),
    ],
  );
  @override
  String selectedMonth = '2026-10';
  @override
  bool loading = false;
  @override
  bool loaded = true;
  @override
  Future<void> load([String? value]) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  tearDown(() => getIt.reset());

  testWidgets('hidden balances: the day keeps spending, hides income', (
    t,
  ) async {
    getIt.registerSingleton<CalendarViewModel>(_Calendar());
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        builder: (context, child) =>
            BalancesHiddenScope(hidden: true, child: child!),
        home: const CalendarPage(),
      ),
    );
    await t.pump();
    await t.tap(find.text('20'));
    await t.pumpAndSettle();
    expect(find.textContaining('65.000'), findsOneWidget);
    expect(find.textContaining('18.500.000'), findsNothing);
  });
}
