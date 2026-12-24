import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/router/nav_back.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/freeva_icon_button.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../categories/domain/finance_category.dart';
import '../../../categories/presentation/viewmodels/category_view_model.dart';
import '../../../recurring/domain/recurring_rule.dart';
import '../../../recurring/presentation/viewmodels/recurring_view_model.dart';
import '../../../recurring/presentation/widgets/recurring_paid_sheet.dart';
import '../../../transactions/presentation/viewmodels/transaction_view_model.dart';
import '../../../transactions/presentation/widgets/transaction_detail_sheet.dart';
import '../viewmodels/calendar_view_model.dart';
import '../widgets/calendar_agenda.dart';
import '../widgets/calendar_grid.dart';

/// Lịch tài chính: the month, the picked day and what is still to come.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late final CalendarViewModel model = getIt<CalendarViewModel>();
  late final RecurringViewModel recurring = getIt<RecurringViewModel>();
  late final CategoryViewModel categories = getIt<CategoryViewModel>();

  /// The day tapped; today of the running month until then.
  String? _picked;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _reload();
      categories.load();
    });
  }

  void _reload() {
    model.load();
    recurring.load();
  }

  DateTime get _monthDate => DateTime.parse('${model.selectedMonth}-01');

  String? get _selected {
    final today = model.month?.today;
    return _picked ??
        (today != null && today.startsWith(model.selectedMonth) ? today : null);
  }

  FinanceCategory? _category(String? id) =>
      categories.categories.where((item) => item.id == id).firstOrNull;

  void _shift(int months) {
    setState(() => _picked = null);
    model.shiftMonth(months);
  }

  Future<void> _openRule(String id) async {
    await context.push('/me/recurring/$id');
    if (mounted) _reload();
  }

  Future<void> _openTransaction(String id) async {
    final transactions = getIt<TransactionViewModel>();
    if (!transactions.composerReady) await transactions.load();
    final bundle = await transactions.open(id);
    if (!mounted) return;
    if (bundle == null) {
      showFreevaToast(context, message: S.of(context).transactionError);
      return;
    }
    await openTransactionDetail(context, transactions, bundle);
    if (mounted) _reload();
  }

  Future<void> _paid(RecurringRule rule) async {
    final done = await showRecurringPaidSheet(
      context,
      recurring,
      rule,
      category: _category(rule.categoryId),
    );
    if (done != true || !mounted) return;
    showFreevaToast(context, message: S.of(context).recConfirmed);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: FreevaTopBar(
        title: s.calendarTitle,
        onLeading: () => context.popOrGo('/me'),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([model, recurring, categories]),
        builder: (context, _) => _body(context, s),
      ),
    );
  }

  Widget _body(BuildContext context, S s) {
    final margin = context.screenMargin;
    final error = ErrorRetry(
      title: s.calendarLoadError,
      message: s.homeErrorBody,
      onRetry: model.load,
    );
    final data = model.month;
    if (data == null) {
      return model.failure != null
          ? error
          : Padding(
              padding: EdgeInsets.all(margin),
              child: const SkeletonRows(count: 6),
            );
    }
    final locale = Localizations.localeOf(context).toString();
    // The month asked for is not here yet, or could not be read.
    final waiting = data.month != model.selectedMonth;
    return RefreshIndicator(
      onRefresh: () => Future.wait([model.load(), recurring.load()]),
      child: ListView(
        padding: EdgeInsets.fromLTRB(margin, FreevaSpace.s2, margin, 28),
        children: [
          Row(
            children: [
              FreevaIconButton(
                icon: LucideIcons.chevronLeft,
                label: s.calendarPrevMonth,
                onPressed: model.loading ? null : () => _shift(-1),
              ),
              Expanded(
                child: Text(
                  toBeginningOfSentenceCase(
                    DateFormat.yMMMM(locale).format(_monthDate),
                  ),
                  textAlign: TextAlign.center,
                  style: FreevaTypography.titleM.copyWith(
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
              FreevaIconButton(
                icon: LucideIcons.chevronRight,
                label: s.calendarNextMonth,
                onPressed: model.loading ? null : () => _shift(1),
              ),
            ],
          ),
          const SizedBox(height: FreevaSpace.s2),
          CalendarGrid(
            month: _monthDate,
            data: data,
            selected: _selected,
            onSelect: (date) => setState(() => _picked = date),
          ),
          const SizedBox(height: FreevaSpace.s3),
          const CalendarLegend(),
          if (!waiting)
            CalendarAgenda(
              data: data,
              selected: _selected,
              rules: recurring.rules,
              categoryOf: _category,
              onRule: _openRule,
              onTransaction: _openTransaction,
              onPaid: _paid,
            )
          else if (model.failure != null)
            error
          else
            const Padding(
              padding: EdgeInsets.only(top: FreevaSpace.s4),
              child: SkeletonRows(count: 3),
            ),
        ],
      ),
    );
  }
}
