import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/currency_catalog.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../categories/domain/finance_category.dart';
import '../../../recurring/domain/recurring_rule.dart';
import '../../../recurring/presentation/widgets/recurring_labels.dart';
import '../../../recurring/presentation/widgets/recurring_row.dart';
import '../../domain/calendar_month.dart';

/// Under the grid: the picked day, then what is still to pay or to post this
/// month. Every row opens what it stands for; a waiting bill can be paid here.
class CalendarAgenda extends StatelessWidget {
  const CalendarAgenda({
    required this.data,
    required this.selected,
    required this.rules,
    required this.categoryOf,
    required this.onRule,
    required this.onTransaction,
    required this.onPaid,
    super.key,
  });

  final CalendarMonth data;
  final String? selected;
  final List<RecurringRule> rules;
  final FinanceCategory? Function(String? id) categoryOf;
  final ValueChanged<String> onRule;
  final ValueChanged<String> onTransaction;
  final ValueChanged<RecurringRule> onPaid;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final picked = selected;
    final day = picked == null ? null : data.dayOn(picked);
    final upcoming = data.upcoming(except: picked);
    // A past month has nothing to come: only its days matter.
    final past = data.month.compareTo(data.today.substring(0, 7)) < 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (picked != null) ...[
          SectionHeader(_dayTitle(context, s, picked)),
          if (day == null)
            _Hint(s.calendarDayEmpty)
          else
            SettingsGroup(children: _rows(context, s, day)),
        ],
        if (upcoming.isNotEmpty) ...[
          SectionHeader(s.calendarUpcoming),
          SettingsGroup(
            children: [for (final day in upcoming) ..._rows(context, s, day)],
          ),
        ] else if (!past) ...[
          SectionHeader(s.calendarUpcoming),
          _Hint(s.calendarUpcomingEmpty),
        ],
      ],
    );
  }

  String _dayTitle(BuildContext context, S s, String date) => s.txDayHeader(
    date == data.today
        ? s.txToday
        : DateFormat(
            'EEEE',
            Localizations.localeOf(context).toString(),
          ).format(DateTime.parse(date)),
    dayMonth(date),
  );

  List<Widget> _rows(BuildContext context, S s, CalendarDay day) => [
    for (final bill in day.bills) _bill(context, s, bill),
    for (final item in day.recurring) _recurring(context, s, item),
    for (final item in day.transactions) _transaction(context, s, item),
  ];

  String _money(BuildContext context, BigInt minor, String currency) =>
      formatMoneyText(
        minor.abs(),
        CurrencyCatalog.current.digits(currency),
        Localizations.localeOf(context).toString(),
      );

  /// The rule while this due day is the one waiting for "Ghi đã trả".
  RecurringRule? _payable(CalendarBillItem bill) => rules
      .where(
        (rule) =>
            rule.id == bill.id &&
            rule.active &&
            rule.nextExecutionDate == bill.dueOn,
      )
      .firstOrNull;

  Widget _bill(BuildContext context, S s, CalendarBillItem bill) {
    final c = context.colors;
    final money = _money(context, bill.amountMinor, bill.currencyCode);
    final amount = bill.paid ? money : maskMoney(context, money);
    final rule = bill.paid ? null : _payable(bill);
    final days = daysBetween(data.today, bill.dueOn);
    final (tag, bg, fg) = bill.paid
        ? (s.billsStatusPaid, c.statusSuccessBg, c.statusSuccess)
        : bill.overdue
        ? (s.recTagOverdue, c.statusDangerBg, c.statusDanger)
        : days == 0
        ? (s.recTagToday, c.statusWarningBg, c.statusWarning)
        : days > 0 && days <= 7
        ? (s.recTagDays(days), c.statusWarningBg, c.statusWarning)
        : (null, null, null);
    final shown = bill.amountKind == 'estimated' && !bill.paid
        ? s.recAbout(amount)
        : amount;
    return RecurringRow(
      type: 'expense',
      category: categoryOf(bill.categoryId),
      title: bill.name,
      subtitle: [
        s.recDueOn(dayMonth(bill.dueOn)),
        if (rule != null) shown,
      ].join(' · '),
      amount: shown,
      tag: tag,
      tagBackground: bg,
      tagColor: fg,
      minHeight: 64,
      onTap: () => onRule(bill.id),
      onPaid: rule == null ? null : () => onPaid(rule),
      paidLabel: s.recPaid,
    );
  }

  Widget _recurring(BuildContext context, S s, CalendarRecurringItem item) =>
      RecurringRow(
        type: item.type,
        category: categoryOf(item.categoryId),
        title: item.name ?? item.categoryName ?? _kind(s, item.type),
        subtitle: s.calendarAutoOn(dayMonth(item.occurredOn)),
        amount: _signed(
          item.type,
          maskMoney(
            context,
            _money(context, item.amountMinor, item.currencyCode),
          ),
        ),
        minHeight: 64,
        onTap: () => onRule(item.id),
      );

  Widget _transaction(BuildContext context, S s, CalendarTransactionItem item) {
    final type = _kind(s, item.type);
    final kind = item.categoryName ?? type;
    final title = item.name ?? kind;
    final subtitle = item.name == null ? type : kind;
    final money = _money(context, item.amountMinor, item.currencyCode);
    // Only what was spent or moved stays readable.
    final open = item.type == 'expense' || item.type == 'transfer';
    return RecurringRow(
      type: item.categoryId != null && item.type != 'income'
          ? 'expense'
          : item.type,
      category: categoryOf(item.categoryId),
      title: title,
      subtitle: subtitle == title ? null : subtitle,
      amount: _signed(item.type, open ? money : maskMoney(context, money)),
      minHeight: 64,
      onTap: () => onTransaction(item.id),
    );
  }

  static String _signed(String type, String amount) => switch (type) {
    'income' || 'refund' => '+$amount',
    'expense' => '−$amount',
    _ => amount,
  };

  static String _kind(S s, String type) => switch (type) {
    'income' => s.recurringTypeIncome,
    'expense' => s.recurringTypeExpense,
    'refund' => s.transactionRefund,
    'adjustment' => s.transactionAdjustment,
    'debt' => s.transactionDebt,
    'investment' => s.transactionInvestment,
    _ => s.txTransferTitle,
  };
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    child: Text(
      text,
      style: FreevaTypography.bodyM.copyWith(
        color: context.colors.textSecondary,
      ),
    ),
  );
}
