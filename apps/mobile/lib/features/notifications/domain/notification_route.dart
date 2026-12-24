import 'notification_models.dart';

/// Screen an inbox notification opens, or null when it only gets read.
/// A budget opens this month's spending, or its own month once that is over.
String? routeForNotification(
  InboxNotification item, {
  required DateTime today,
}) {
  final list = _listRoute(item.kind);
  return switch (item.kind) {
    NotificationKind.budget => _budgetRoute(item.params['periodFrom'], today),
    NotificationKind.card => _withId(list, item.params['accountId']),
    NotificationKind.debt => _withId(list, item.params['debtId']),
    _ => list,
  };
}

/// Same for a tapped push, which carries only the API `kind`; null just opens
/// the app.
String? routeForOpenedKind(String kind) =>
    switch (notificationKindFromApi(kind)) {
      final kind? => _listRoute(kind),
      null => null,
    };

String? _listRoute(NotificationKind kind) => switch (kind) {
  NotificationKind.dailyLog => '/record?type=expense',
  NotificationKind.budget => _spending,
  NotificationKind.card => '/wallets',
  NotificationKind.recurring => '/me/recurring',
  NotificationKind.debt => '/me/debts',
  _ => null,
};

const _spending = '/spending';

String _budgetRoute(Object? from, DateTime today) {
  final start = DateTime.tryParse('$from');
  if (start == null) return _spending;
  final end = DateTime(start.year, start.month + 1, start.day);
  return today.isBefore(end) ? _spending : '/budgets?on=$from';
}

String? _withId(String? list, Object? id) => id is String ? '$list/$id' : list;
