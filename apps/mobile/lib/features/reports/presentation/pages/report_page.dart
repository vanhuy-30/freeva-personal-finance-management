import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/top_location.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../wallets/domain/wallet.dart';
import '../../../wallets/presentation/viewmodels/wallet_view_model.dart';
import '../../domain/report.dart';
import '../../domain/report_period.dart';
import '../viewmodels/report_view_model.dart';
import '../widgets/report_body.dart';

/// Báo cáo, a tab root (bottom nav stays).
class ReportPage extends StatefulWidget {
  const ReportPage({this.on, super.key});

  /// Opens the month holding this date (`yyyy-MM-dd`) instead of the current
  /// one. Taken out of the address once used, so the tab does not jump back.
  final String? on;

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
  }

  @override
  void initState() {
    super.initState();
    _walletsSeen = _walletModel?.wallets;
    _walletModel?.addListener(_walletsChanged);
    model = getIt<ReportViewModel>()..beginVisit();
    _visit(widget.on);
  }

  @override
  void didUpdateWidget(ReportPage old) {
    super.didUpdateWidget(old);
    if (widget.on != null && widget.on != old.on) _visit(widget.on);
  }

  void _visit(String? on) {
    final month = on != null && isCalendarDate(on) ? on : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Also drops the reload started by coming back to the tab.
      model.beginVisit();
      model.load(ReportPeriodQuery.month(on: month));
      if (on != null) _router?.go('/reports');
    });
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
