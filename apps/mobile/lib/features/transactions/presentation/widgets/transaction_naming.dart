import 'package:flutter/widgets.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../categories/domain/category_rules.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../categories/domain/finance_category.dart';
import '../../../categories/presentation/widgets/category_badge.dart';
import '../../../tags/domain/tag.dart';
import '../../../wallets/domain/wallet.dart';
import '../../domain/transaction.dart';

/// How one transaction reads in a list. Title: store, else the category
/// (transfer: note, else "Chuyển ví"). Second line: "category · wallet", or
/// "wallet · “note”" when the title already is the category; transfers show
/// "From → To".
class TransactionLabel {
  const TransactionLabel({
    required this.icon,
    this.emoji,
    required this.title,
    required this.detail,
    required this.category,
    required this.minor,
    required this.currency,
    required this.tone,
    required this.tags,
    this.sensitive,
  });

  final IconData icon;

  /// The category's own emoji, drawn instead of [icon].
  final String? emoji;
  final String title;
  final String detail;
  final String category;
  final BigInt minor;
  final String currency;
  final MoneyTone tone;
  final List<String> tags;

  /// Lent and invested money is hidden though it reads like spending.
  final bool? sensitive;
}

class TransactionNaming {
  TransactionNaming(
    this.s, {
    required List<FinanceCategory> categories,
    required List<Wallet> wallets,
    List<Tag> tags = const [],
  }) : _categories = {for (final c in categories) c.id: c},
       _wallets = {for (final w in wallets) w.id: w.draft.name},
       _tags = {for (final t in tags) t.id: t.name};

  final S s;
  final Map<String, FinanceCategory> _categories;
  final Map<String, String> _wallets;
  final Map<String, String> _tags;

  String wallet(String id) => _wallets[id] ?? '';
  String? categoryName(String? id) => _categories[id]?.name;

  static MoneyTone tone(TransactionType? type) => switch (type) {
    TransactionType.income || TransactionType.refund => MoneyTone.income,
    TransactionType.transfer => MoneyTone.transfer,
    _ => MoneyTone.expense,
  };

  IconData icon(TransactionType? type, String? categoryId) => switch (type) {
    TransactionType.transfer => categoryIcon('transfer'),
    TransactionType.adjustment => LucideIcons.scale,
    TransactionType.debt => LucideIcons.handshake,
    TransactionType.refund => LucideIcons.rotateCcw,
    TransactionType.investment => LucideIcons.chartLine,
    _ => categoryIcon(_categories[categoryId]?.iconToken),
  };

  String? emoji(TransactionType? type, String? categoryId) => switch (type) {
    TransactionType.transfer ||
    TransactionType.adjustment ||
    TransactionType.debt ||
    TransactionType.refund ||
    TransactionType.investment => null,
    _ => categoryEmoji(_categories[categoryId]?.iconToken),
  };

  String kind(TransactionType type) => switch (type) {
    TransactionType.expense => s.txKindExpense,
    TransactionType.income => s.txKindIncome,
    TransactionType.transfer => s.txKindTransfer,
    TransactionType.adjustment => s.txKindAdjustment,
    TransactionType.debt => s.txKindDebt,
    TransactionType.refund => s.txKindRefund,
    TransactionType.investment => s.txKindInvestment,
  };

  TransactionLabel label(TransactionBundle row) {
    final first = row.legs.first;
    final notes = _clean(row.notes);
    final merchant = _clean(row.merchant);
    final debt = row.type == TransactionType.debt;
    final investment = row.type == TransactionType.investment;
    final adjustment =
        row.type == TransactionType.adjustment || debt || investment;
    final category = debt
        ? s.txDebtTitle
        : investment
        ? s.txInvestmentTitle
        : adjustment
        ? s.txAdjustTitle
        : row.type == TransactionType.transfer
        ? s.txTransferTitle
        : categoryName(row.categoryId) ?? s.homeUncategorized;
    final String title;
    final String detail;
    if (row.type == TransactionType.transfer) {
      title = notes ?? s.txTransferTitle;
      final to = row.legs.length == 2 ? wallet(row.legs.last.accountId) : '';
      detail = [
        wallet(first.accountId),
        to,
      ].where((p) => p.isNotEmpty).join(' → ');
    } else if (row.type == TransactionType.refund) {
      // Not income: money back on the expense's category.
      title = s.txRefundTitle;
      detail = _join([category, wallet(first.accountId)]);
    } else if (adjustment) {
      title = category;
      detail = _join([wallet(first.accountId), if (notes != null) '“$notes”']);
    } else if (merchant != null) {
      title = merchant;
      detail = _join([category, wallet(first.accountId)]);
    } else {
      title = category;
      detail = _join([wallet(first.accountId), if (notes != null) '“$notes”']);
    }
    return TransactionLabel(
      icon: icon(row.type, row.categoryId),
      emoji: emoji(row.type, row.categoryId),
      title: title,
      detail: detail,
      category: category,
      minor: first.amountMinor.abs(),
      currency: first.currencyCode,
      // The sign matters here: it moved the balance up or down.
      tone: adjustment
          ? (first.amountMinor >= BigInt.zero
                ? MoneyTone.income
                : MoneyTone.expense)
          : tone(row.type),
      sensitive:
          row.type == TransactionType.debt ||
              row.type == TransactionType.investment
          ? true
          : null,
      tags: [
        for (final id in row.tagIds)
          if (_tags[id] != null) _tags[id]!,
      ],
    );
  }

  static String? _clean(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  static String _join(List<String> parts) =>
      parts.where((p) => p.isNotEmpty).join(' · ');
}
