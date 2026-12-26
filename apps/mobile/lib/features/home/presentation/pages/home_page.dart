import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/top_location.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/season/season_scenes.dart';
import '../../../../core/season/season_scope.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_banner.dart';
import '../../../../core/widgets/balance_card.dart';
import '../../../auth/presentation/widgets/session_alert_banner.dart';
import '../../../debts/presentation/viewmodels/debt_view_model.dart';
import '../../../goals/presentation/viewmodels/goal_view_model.dart';
import '../../../wallets/domain/wallet.dart';
import '../../../wallets/presentation/viewmodels/wallet_view_model.dart';
import '../../../insights/presentation/viewmodels/insights_view_model.dart';
import '../../../notifications/presentation/viewmodels/notification_view_model.dart';
import '../../../onboarding/domain/onboarding_answers.dart';
import '../../../onboarding/presentation/viewmodels/first_run_nudges_view_model.dart';
import '../../../onboarding/presentation/widgets/daily_log_ask_sheet.dart';
import '../viewmodels/home_view_model.dart';
import '../../domain/first_run_checklist.dart';
import '../../domain/overview.dart';
import '../widgets/balance_section.dart';
import '../widgets/first_run_steps_sheet.dart';
import '../widgets/next_step_card.dart';
import '../widgets/overview_blocks.dart';
import '../widgets/overview_header.dart';
import '../widgets/overview_states.dart';
import '../widgets/quick_actions.dart';
import '../widgets/season_header.dart';

/// Tổng quan. Partial failures never block the greeting, quick actions or +.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeViewModel model = getIt<HomeViewModel>();
  final _scroll = ScrollController();
  GoRouter? _router;
  String? _lastPath;

  /// Not registered in some widget tests.
  final FirstRunNudgesViewModel? _nudges =
      getIt.isRegistered<FirstRunNudgesViewModel>()
      ? getIt<FirstRunNudgesViewModel>()
      : null;

  /// Not registered in some widget tests.
  final InsightsViewModel? _insights = getIt.isRegistered<InsightsViewModel>()
      ? getIt<InsightsViewModel>()
      : null;

  /// Every wallet or transaction write reloads the wallets list; Overview
  /// follows it instead of waiting for a pull-to-refresh or a route change
  /// (`Navigator.pop` does not always reach the router listener).
  final WalletViewModel? _walletModel = getIt.isRegistered<WalletViewModel>()
      ? getIt<WalletViewModel>()
      : null;

  /// The checklist's debt and saving rows read these; not registered in some
  /// widget tests.
  final DebtViewModel? _debts = getIt.isRegistered<DebtViewModel>()
      ? getIt<DebtViewModel>()
      : null;
  final GoalViewModel? _goals = getIt.isRegistered<GoalViewModel>()
      ? getIt<GoalViewModel>()
      : null;
  List<Wallet>? _walletsSeen;
  OverviewData? _checked;
  OverviewData? _insightsFor;
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    model.addListener(_modelChanged);
    model.addListener(_loadInsights);
    _nudges?.addListener(_nudgesChanged);
    _walletsSeen = _walletModel?.wallets;
    _walletModel?.addListener(_walletsChanged);
    if (model.data == null) Future.microtask(model.load);
    Future.microtask(_loadInsights);
  }

  /// "Đáng chú ý" (S.1) follows each fresh Overview load, pull-to-refresh
  /// included; its failure stays inside the card.
  void _loadInsights() {
    final data = model.data;
    final insights = _insights;
    if (!mounted || insights == null || data == null) return;
    if (identical(data, _insightsFor)) return;
    _insightsFor = data;
    insights.load();
  }

  /// After each fresh load: maybe offer the daily log reminder.
  Future<void> _modelChanged() async {
    final data = model.data;
    if (data == null || identical(data, _checked)) return;
    _loadChecklistParts();
    final nudges = _nudges;
    if (nudges == null) return;
    _checked = data;
    await nudges.check(
      trackGoal: model.purposes.contains(OnboardingGoal.track),
      hasTransactions: data.recent.isNotEmpty,
    );
  }

  bool get _savePurpose => model.purposes.contains(OnboardingGoal.save);

  /// Debts are not part of Overview; load them only while the checklist
  /// still asks about them. Saving goals load with the goals block.
  void _loadChecklistParts() {
    final debts = _debts;
    if (debts == null || debts.loading || debts.all.isNotEmpty) return;
    if (model.checklistHidden ||
        !model.purposes.contains(OnboardingGoal.debt) ||
        model.checklistSkipped.contains('debt')) {
      return;
    }
    debts.load();
  }

  void _walletsChanged() {
    final wallets = _walletModel?.wallets;
    if (!mounted || identical(wallets, _walletsSeen)) return;
    _walletsSeen = wallets;
    model.load();
    if (_savePurpose) getIt<GoalViewModel>().load();
  }

  void _nudgesChanged() {
    final nudges = _nudges;
    if (nudges == null || _sheetOpen || !mounted) return;
    if (!nudges.askDailyLog) return;
    // Only over Tổng quan itself, not a screen pushed on top of it.
    if (_lastPath != null && _lastPath != '/home') return;
    _sheetOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showDailyLogAskSheet(context, getIt<NotificationViewModel>());
      _sheetOpen = false;
      await nudges.dailyLogAnswered();
    });
  }

  FirstRunChecklist? _checklist() {
    final data = model.data;
    if (data == null) return null;
    return FirstRunChecklist.of(
      data,
      pending: model.pending.length,
      hasPin: model.hasPin,
      pinSkipped: model.pinStepSkipped,
      hidden: model.checklistHidden,
      purposes: model.purposes,
      skipped: model.checklistSkipped,
      hasDebt: _debts?.all.isNotEmpty ?? false,
      hasGoal: _goals?.active.isNotEmpty ?? false,
    );
  }

  late final Listenable _checklistSources = Listenable.merge([
    model,
    _debts,
    _goals,
  ]);

  void _skipStep(ChecklistStep step) => step == ChecklistStep.pin
      ? model.skipPinStep()
      : model.skipChecklistStep(step.name);

  Future<void> _showSteps() async {
    final step = await showFirstRunSteps(
      context,
      listenable: _checklistSources,
      checklist: _checklist,
      onSkip: _skipStep,
    );
    if (step == null || !mounted) return;
    await openChecklistStep(
      context,
      step,
      onReturn: step == ChecklistStep.wallet ? model.load : null,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.maybeOf(context);
    if (router == _router) return;
    _router?.routerDelegate.removeListener(_routeChanged);
    _router = router?..routerDelegate.addListener(_routeChanged);
  }

  /// Coming back to Overview (after recording, editing a wallet…) refreshes.
  void _routeChanged() {
    final router = _router;
    final path = router == null ? null : topLocation(router);
    if (path == '/home' && _lastPath != null && _lastPath != '/home') {
      model.load();
      if (_savePurpose) getIt<GoalViewModel>().load();
    }
    _lastPath = path;
  }

  @override
  void dispose() {
    _scroll.dispose();
    model.removeListener(_modelChanged);
    model.removeListener(_loadInsights);
    _nudges?.removeListener(_nudgesChanged);
    _walletModel?.removeListener(_walletsChanged);
    _router?.routerDelegate.removeListener(_routeChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _checklistSources,
    builder: (context, _) {
      final s = S.of(context);
      final data = model.data;
      final margin = context.screenMargin;
      final checklist = _checklist();
      final card = checklist == null || !checklist.visible
          ? null
          : NextStepCard(
              checklist: checklist,
              onShowAll: _showSteps,
              onWalletAdded: model.load,
              onSkip: _skipStep,
              onHide: model.hideChecklist,
            );
      const gap = SizedBox(height: OverviewBlocks.gap);
      final offline = model.status == HomeStatus.offline && data != null;
      final look = SeasonScope.of(context);
      final season = look == null ? null : SeasonScene.of(look.season);
      final scene = Theme.of(context).brightness == Brightness.dark
          ? season?.overviewDark
          : season?.overview;
      final statusBar = scene == null
          ? 0.0
          : MediaQuery.viewPaddingOf(context).top;
      final header = OverviewHeader(
        name: model.displayName,
        today: model.today,
        look: look,
      );
      final balance = BalanceSection(model: model);
      return Scaffold(
        body: Stack(
          children: [
            SafeArea(
              top: scene == null,
              bottom: false,
              child: RefreshIndicator(
                edgeOffset: statusBar,
                onRefresh: model.load,
                child: ListView(
                  controller: _scroll,
                  padding: EdgeInsets.fromLTRB(
                    margin,
                    statusBar + FreevaSpace.s4,
                    margin,
                    FreevaLayout.navReserve,
                  ),
                  children: [
                    if (scene != null)
                      SeasonHeader(scene: scene, margin: margin, child: header)
                    else ...[
                      header,
                      // The offline banner sits 14 under the header, 22 above the card.
                      SizedBox(height: offline ? 14 : gap.height),
                    ],
                    SessionAlertBanner(onReview: () => context.go('/me')),
                    if (offline) ...[
                      FreevaBanner(
                        icon: LucideIcons.cloudOff,
                        message: s.homeOfflineHeading,
                        detail: s.homeOfflineDetail(
                          DateFormat.Hm().format(data.loadedAt),
                        ),
                      ),
                      gap,
                    ],
                    if (checklist == null || !checklist.replacesBalance) ...[
                      if (scene == null)
                        balance
                      else
                        WashTint(
                          color: scene.wash,
                          child: SeasonCardArt(
                            scene: scene,
                            margin: margin,
                            child: balance,
                          ),
                        ),
                      gap,
                    ],
                    if (card != null) ...[card, gap],
                    QuickActions(
                      purposes: model.purposes,
                      expanded: model.quickActionsExpanded,
                      onExpandedChanged: model.setQuickActionsExpanded,
                    ),
                    const SizedBox(height: FreevaSpace.s4),
                    if (data != null)
                      OverviewBlocks(model: model, data: data)
                    else if (model.status == HomeStatus.loading)
                      const BlocksSkeleton(),
                  ],
                ),
              ),
            ),
            if (scene != null) StatusBarShade(controller: _scroll),
          ],
        ),
      );
    },
  );
}
