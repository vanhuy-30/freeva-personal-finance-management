import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/money/currency_catalog.dart';
import '../../../core/money/money_text.dart';
import '../../../core/theme/lucide_icons.g.dart';
import '../../../core/widgets/balances_hidden_scope.dart';
import '../../budgets/domain/budget.dart';
import '../../debts/domain/personal_debt.dart';
import '../../recurring/domain/recurring_rule.dart';
import '../../wallets/domain/credit_card_status.dart';
import '../../wallets/domain/wallet.dart';
import '../domain/notification_models.dart';
import 'notification_copy.dart';

/// Icon colour of a row.
enum InboxTone { blue, amber, cyan, red, grey }

/// The button under a row.
enum InboxAction { record, markPaid }

class InboxRow {
  const InboxRow({
    required this.title,
    required this.body,
    required this.icon,
    required this.tone,
    this.action,
    this.bill,
  });

  final String title;
  final String body;
  final IconData icon;
  final InboxTone tone;
  final InboxAction? action;

  /// The bill [InboxAction.markPaid] confirms.
  final RecurringRule? bill;
}

/// What the reminders point at, as far as it has been loaded. A reminder only
/// carries ids, so names and amounts are the ones of now.
class InboxLookup {
  const InboxLookup({
    this.wallets = const [],
    this.debts = const [],
    this.rules = const [],
    this.budgets = const {},
    this.mainCurrency = 'VND',
    this.hidden = false,
  });

  final List<Wallet> wallets;
  final List<PersonalDebt> debts;
  final List<RecurringRule> rules;

  /// Keyed by the `periodFrom` of the reminder.
  final Map<String, BudgetSummary> budgets;
  final String mainCurrency;

  /// "Ẩn số dư": masks every amount.
  final bool hidden;
}

/// The row for [item]. Falls back to the plain sentence of its kind when what
/// it points at is not there.
InboxRow inboxRow(
  S s,
  InboxNotification item,
  InboxLookup lookup,
  DateTime today,
) {
  final day = DateTime(today.year, today.month, today.day);
  return switch (item.titleKey) {
    'card_due' => _cardDue(s, item, lookup),
    'card_near_limit' || 'card_high_debt' => _cardUsage(s, item, lookup),
    'debt_due' || 'debt_overdue' => _debt(s, item, lookup),
    'bill_due' || 'bill_overdue' => _bill(s, item, lookup, day),
    'recurring_soon' => _recurring(s, item, lookup),
    'budget_threshold' => _budget(s, item, lookup),
    'daily_log' => _plain(
      s,
      item,
      LucideIcons.penLine,
      InboxTone.blue,
      action: DateUtils.isSameDay(item.createdAt.toLocal(), day)
          ? InboxAction.record
          : null,
    ),
    _ => switch (item.kind) {
      NotificationKind.security => _plain(
        s,
        item,
        LucideIcons.smartphone,
        InboxTone.grey,
      ),
      _ => _plain(s, item, LucideIcons.bell, InboxTone.grey),
    },
  };
}

InboxRow _plain(
  S s,
  InboxNotification item,
  IconData icon,
  InboxTone tone, {
  InboxAction? action,
  String? title,
  String? body,
  RecurringRule? bill,
}) => InboxRow(
  title: title ?? inboxTitle(s, item),
  body: body ?? inboxBody(s, item),
  icon: icon,
  tone: tone,
  action: action,
  bill: bill,
);

InboxRow _cardDue(S s, InboxNotification item, InboxLookup lookup) {
  final card = _wallet(lookup, item.params['accountId']);
  final days = int.tryParse('${item.params['days']}');
  if (card == null || days == null) {
    return _plain(s, item, LucideIcons.creditCard, InboxTone.cyan);
  }
  final created = item.createdAt.toLocal();
  final due = DateTime(created.year, created.month, created.day + days);
  final date = _shortDate(s, due);
  final statement = card.statement;
  // The server's statement may have moved on to a later cycle.
  final left = statement != null && !DateUtils.isSameDay(statement.dueOn, due)
      ? null
      : closedStatementDue(card, due);
  final used = card.balance < BigInt.zero ? -card.balance : BigInt.zero;
  final String body;
  if (left == BigInt.zero) {
    body = s.notifyInboxCardPaid(date);
  } else if (left != null) {
    body = s.notifyInboxCardPayBy(
      _money(lookup, s, left, card.draft.currency),
      date,
    );
  } else if (statement == null && used > BigInt.zero) {
    body = s.notifyInboxCardOwed(
      _money(lookup, s, used, card.draft.currency),
      date,
    );
  } else {
    body = s.notifyInboxCardDueOn(date);
  }
  return _plain(
    s,
    item,
    LucideIcons.creditCard,
    InboxTone.cyan,
    title: s.notifyInboxCardDueNamed(card.draft.name),
    body: body,
  );
}

InboxRow _cardUsage(S s, InboxNotification item, InboxLookup lookup) {
  final card = _wallet(lookup, item.params['accountId']);
  if (card == null) {
    return _plain(s, item, LucideIcons.creditCard, InboxTone.cyan);
  }
  final name = card.draft.name;
  return _plain(
    s,
    item,
    LucideIcons.creditCard,
    InboxTone.cyan,
    title: item.titleKey == 'card_near_limit'
        ? s.notifyInboxCardNearLimitNamed(name)
        : s.notifyInboxCardHighDebtNamed(name),
    body: s.notifyInboxCardUsed('${item.params['threshold']}'),
  );
}

InboxRow _debt(S s, InboxNotification item, InboxLookup lookup) {
  final overdue = item.titleKey == 'debt_overdue';
  final tone = overdue ? InboxTone.red : InboxTone.amber;
  final debt = lookup.debts
      .where((d) => d.id == item.params['debtId'])
      .firstOrNull;
  final due = DateTime.tryParse('${item.params['dueDate']}');
  if (debt == null || debt.settled || due == null) {
    return _plain(s, item, LucideIcons.handHelping, tone);
  }
  final name = debt.counterparty;
  final amount = _money(lookup, s, debt.outstandingMinor, debt.currencyCode);
  final date = _shortDate(s, due);
  return _plain(
    s,
    item,
    LucideIcons.handHelping,
    tone,
    title: debt.lent
        ? (overdue
              ? s.notifyInboxDebtLentOverdue(name)
              : s.notifyInboxDebtLentDue(name))
        : (overdue
              ? s.notifyInboxDebtBorrowedOverdue(name)
              : s.notifyInboxDebtBorrowedDue(name)),
    body: debt.lent
        ? s.notifyInboxDebtLentBody(amount, date)
        : s.notifyInboxDebtBorrowedBody(amount, date),
  );
}

InboxRow _bill(
  S s,
  InboxNotification item,
  InboxLookup lookup,
  DateTime today,
) {
  final overdue = item.titleKey == 'bill_overdue';
  final tone = overdue ? InboxTone.red : InboxTone.amber;
  final rule = _rule(lookup, item.params['ruleId']);
  final dueDate = '${item.params['dueDate']}';
  final due = DateTime.tryParse(dueDate);
  if (rule == null || due == null) {
    return _plain(s, item, LucideIcons.zap, tone);
  }
  // Paid or moved: the rule has gone on to another due day.
  final waiting =
      rule.active && rule.isRemind && rule.nextExecutionDate == dueDate;
  var amount = _money(lookup, s, rule.amountMinor.abs(), rule.currencyCode);
  if (rule.amountKind == 'estimated') amount = s.notifyInboxAbout(amount);
  final date = _shortDate(s, due);
  final days = DateUtils.dateOnly(due).difference(today).inHours / 24;
  final name = rule.name?.trim() ?? '';
  return _plain(
    s,
    item,
    LucideIcons.zap,
    tone,
    title: name.isEmpty
        ? null
        : overdue
        ? s.notifyInboxBillOverdueNamed(name)
        : s.notifyInboxBillDueNamed(name, date),
    body: !waiting
        ? s.notifyInboxAmountDue(amount, date)
        : days < 0
        ? s.notifyInboxBillDaysLate(amount, -days.round())
        : s.notifyInboxBillDaysLeft(amount, days.round()),
    action: waiting ? InboxAction.markPaid : null,
    bill: waiting ? rule : null,
  );
}

InboxRow _recurring(S s, InboxNotification item, InboxLookup lookup) {
  final rule = _rule(lookup, item.params['ruleId']);
  final runs = DateTime.tryParse('${item.params['executionDate']}');
  final name = rule?.name?.trim() ?? '';
  if (rule == null || runs == null) {
    return _plain(s, item, LucideIcons.repeat, InboxTone.amber);
  }
  return _plain(
    s,
    item,
    LucideIcons.repeat,
    InboxTone.amber,
    title: name.isEmpty ? null : s.notifyInboxRecurringNamed(name),
    body: s.notifyInboxRecurringAmount(
      _money(lookup, s, rule.amountMinor.abs(), rule.currencyCode),
      _shortDate(s, runs),
    ),
  );
}

InboxRow _budget(S s, InboxNotification item, InboxLookup lookup) {
  final budget = lookup.budgets['${item.params['periodFrom']}'];
  final threshold = int.tryParse('${item.params['threshold']}') ?? 0;
  return _plain(
    s,
    item,
    LucideIcons.chartPie,
    threshold >= 100 ? InboxTone.red : InboxTone.amber,
    body: budget == null
        ? null
        : s.notifyInboxBudgetSpent(
            _money(lookup, s, budget.spentMinor, budget.currencyCode),
            _money(lookup, s, budget.limitMinor, budget.currencyCode),
          ),
  );
}

Wallet? _wallet(InboxLookup lookup, Object? id) =>
    lookup.wallets.where((w) => w.id == id).firstOrNull;

RecurringRule? _rule(InboxLookup lookup, Object? id) =>
    lookup.rules.where((r) => r.id == id).firstOrNull;

/// "10.400.000", with the code when it is not the account's currency.
String _money(InboxLookup lookup, S s, BigInt minor, String currency) {
  if (lookup.hidden) return maskedMoney;
  final text = formatMoneyText(
    minor,
    CurrencyCatalog.current.digits(currency),
    s.localeName,
  );
  return currency == lookup.mainCurrency ? text : '$text $currency';
}

String _shortDate(S s, DateTime date) =>
    DateFormat('dd/MM', s.localeName).format(date);
