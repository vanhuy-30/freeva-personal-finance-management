import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/lucide_icons.g.dart';
import '../../../../core/widgets/freeva_icon_button.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../budgets/domain/budget.dart';
import '../../../categories/presentation/viewmodels/category_view_model.dart';
import '../../../debts/presentation/viewmodels/debt_view_model.dart';
import '../../../notifications/domain/notification_models.dart';
import '../../../notifications/domain/notification_route.dart';
import '../../../notifications/presentation/inbox_row.dart';
import '../../../notifications/presentation/viewmodels/notification_view_model.dart';
import '../../../notifications/presentation/widgets/inbox_empty.dart';
import '../../../notifications/presentation/widgets/inbox_list.dart';
import '../../../recurring/presentation/viewmodels/recurring_view_model.dart';
import '../../../recurring/presentation/widgets/recurring_paid_sheet.dart';
import '../../../settings/presentation/widgets/balances_hidden_builder.dart';
import '../../../wallets/presentation/viewmodels/wallet_view_model.dart';

/// Bell target on Overview — in-app inbox from BE-P2-E05.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({this.today, super.key});

  /// Fixed clock for tests; the device's otherwise.
  final DateTime? today;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final NotificationViewModel _model = getIt<NotificationViewModel>();
  final WalletViewModel? _wallets = _maybe();
  final DebtViewModel? _debts = _maybe();
  final RecurringViewModel? _recurring = _maybe();
  final CategoryViewModel? _categories = _maybe();
  final Map<String, BudgetSummary> _budgets = {};

  static T? _maybe<T extends Object>() =>
      getIt.isRegistered<T>() ? getIt<T>() : null;

  DateTime get _today => widget.today ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await _model.loadInbox();
    if (mounted) await _loadDetails();
  }

  /// Loads only what the reminders on screen point at, for names and amounts.
  Future<void> _loadDetails() async {
    bool has(NotificationKind kind) =>
        _model.items.any((item) => item.kind == kind);
    final periods = {
      for (final item in _model.items)
        if (item.kind == NotificationKind.budget)
          if (item.params['periodFrom'] case final String from) from,
    };
    final wallets = _wallets;
    final debts = _debts;
    final recurring = _recurring;
    final categories = _categories;
    await Future.wait([
      if (wallets != null && has(NotificationKind.card)) wallets.load(),
      if (debts != null && has(NotificationKind.debt)) debts.load(),
      if (recurring != null && has(NotificationKind.recurring)) ...[
        recurring.load(),
        recurring.loadWallets(),
      ],
      if (categories != null && has(NotificationKind.recurring))
        categories.load(),
      for (final from in periods) _loadBudget(from),
    ]);
  }

  Future<void> _loadBudget(String from) async {
    final budget = await _model.budgetOf(from);
    if (budget != null && mounted) setState(() => _budgets[from] = budget);
  }

  /// Marks it read and opens the screen it is about.
  void _open(InboxNotification item) {
    if (!item.isRead) _model.markRead(item.id);
    final route = routeForNotification(item, today: _today);
    if (route != null) context.push(route);
  }

  Future<void> _act(InboxNotification item, InboxRow row) async {
    if (row.action == InboxAction.record) return _open(item);
    final recurring = _recurring;
    final bill = row.bill;
    if (recurring == null || bill == null) return _open(item);
    if (!item.isRead) await _model.markRead(item.id);
    if (!mounted) return;
    final done = await showRecurringPaidSheet(
      context,
      recurring,
      bill,
      category: _categories?.categories
          .where((c) => c.id == bill.categoryId)
          .firstOrNull,
    );
    if (done == true && mounted) {
      showFreevaToast(context, message: S.of(context).recConfirmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_model, _wallets, _debts, _recurring]),
      builder: (context, _) => BalancesHiddenBuilder(
        builder: (context, hidden) {
          final items = _model.items;
          final lookup = InboxLookup(
            wallets: _wallets?.wallets ?? const [],
            debts: _debts?.all ?? const [],
            rules: _recurring?.rules ?? const [],
            budgets: _budgets,
            mainCurrency: _wallets?.mainCurrency ?? 'VND',
            hidden: hidden,
          );
          return Scaffold(
            appBar: FreevaTopBar(
              title: s.homeNotifications,
              action: FreevaIconButton(
                icon: LucideIcons.settings,
                label: s.notifyInboxSettings,
                onPressed: () => context.push('/me/notifications'),
              ),
            ),
            body: items.isEmpty
                ? InboxEmpty(onChoose: () => context.push('/me/notifications'))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: InboxList(
                      items: items,
                      today: _today,
                      rowOf: (item) => inboxRow(s, item, lookup, _today),
                      onOpen: _model.busy ? null : _open,
                      onAction: _model.busy ? null : _act,
                      onMarkAllRead: _model.busy ? null : _model.markAllRead,
                    ),
                  ),
          );
        },
      ),
    );
  }
}
