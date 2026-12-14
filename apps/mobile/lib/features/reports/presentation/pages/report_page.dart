import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/top_location.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../insights/presentation/viewmodels/insights_view_model.dart';
import '../../../wallets/domain/wallet.dart';
import '../../../wallets/presentation/viewmodels/wallet_view_model.dart';
import '../../domain/report.dart';
import '../viewmodels/report_view_model.dart';
import '../widgets/report_body.dart';

/// Báo cáo, a tab root (bottom nav stays).
class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  late final ReportViewModel model;
  GoRouter? _router;
  String? _lastPath;

  /// Every wallet or transaction write reloads the wallets list: the report
  /// follows it instead of waiting for a route event.
  final WalletViewModel? _walletModel = getIt.isRegistered<WalletViewModel>()
      ? getIt<WalletViewModel>()
      : null;
  List<Wallet>? _walletsSeen;

  void _walletsChanged() {
    final wallets = _walletModel?.wallets;
    if (!mounted || identical(wallets, _walletsSeen)) return;
    _walletsSeen = wallets;
    model.reload();
    _loadInsights();
  }

  void _loadInsights() {
    if (!getIt.isRegistered<InsightsViewModel>()) return;
    final insights = getIt<InsightsViewModel>();
    if (!insights.loading) Future.microtask(insights.load);
  }

  @override
  void initState() {
    super.initState();
    _walletsSeen = _walletModel?.wallets;
    _walletModel?.addListener(_walletsChanged);
    model = getIt<ReportViewModel>();
    model.beginVisit();
    Future.microtask(() => model.load(const ReportPeriodQuery.month()));
    // The month's findings for the "Nhận định" card; not registered in some tests.
    _loadInsights();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.maybeOf(context);
    if (router == _router) return;
    _router?.routerDelegate.removeListener(_routeChanged);
    _router = router?..routerDelegate.addListener(_routeChanged);
  }

  /// The tab stays alive: coming back to Báo cáo (after recording, editing a
  /// wallet…) reloads the period on screen, like Tổng quan.
  void _routeChanged() {
    final router = _router;
    final path = router == null ? null : topLocation(router);
    if (path == '/reports' && _lastPath != null && _lastPath != '/reports') {
      model.reload();
      _loadInsights();
    }
    _lastPath = path;
  }

  @override
  void dispose() {
    _walletModel?.removeListener(_walletsChanged);
    _router?.routerDelegate.removeListener(_routeChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => Scaffold(
      appBar: FreevaTopBar(
        title: S.of(context).reportTitle,
        kind: FreevaTopBarKind.largeTitle,
      ),
      body: ReportBody(model: model),
    ),
  );
}
