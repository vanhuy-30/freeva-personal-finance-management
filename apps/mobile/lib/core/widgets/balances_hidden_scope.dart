import 'package:flutter/widgets.dart';

/// What a hidden figure shows: a fixed length, so it says nothing about the
/// number of digits.
const maskedMoney = '••••••';

/// The "ẩn số dư" setting, above the navigator so pages and sheets share it.
class BalancesHiddenScope extends InheritedWidget {
  const BalancesHiddenScope({
    required this.hidden,
    required super.child,
    super.key,
  });

  final bool hidden;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<BalancesHiddenScope>()
          ?.hidden ??
      false;

  @override
  bool updateShouldNotify(BalancesHiddenScope old) => old.hidden != hidden;
}

/// [formatted] unless balances are hidden. For balances, debts, investments,
/// income, what is due, budget figures and the month's spending against them;
/// a single expense stays visible.
String maskMoney(BuildContext context, String formatted) =>
    BalancesHiddenScope.of(context) ? maskedMoney : formatted;
