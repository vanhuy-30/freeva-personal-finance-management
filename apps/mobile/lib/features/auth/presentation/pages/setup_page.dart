import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../budgets/domain/budget_use_cases.dart';
import '../../../consent/presentation/widgets/consent_gate.dart';
import '../../../onboarding/presentation/viewmodels/onboarding_view_model.dart';
import '../../../onboarding/presentation/widgets/budget_step.dart';
import '../../../onboarding/presentation/widgets/done_step.dart';
import '../../../onboarding/presentation/widgets/goals_step.dart';
import '../../../profile/domain/profile_use_cases.dart';
import '../../../server_config/domain/app_limits.dart';
import '../../../settings/presentation/viewmodels/settings_view_model.dart';
import '../viewmodels/auth_view_model.dart';
import '../widgets/verify_email_step.dart';

enum SetupStep { verify, goals, budget, done }

/// First run after sign-up (MOB-P6-017): confirm email, consent, what the app
/// is for, currency with the monthly budget, then Hoàn tất. The consent comes
/// before the questions because their answers are saved to the account
/// (MOB-P6-020). Every other step can be left;
/// "Khám phá Freeva" calls [AuthViewModel.finishSetup] and opens the app,
/// where wallets and the PIN are set up. Quitting midway lands in the app on
/// the next launch.
class SetupPage extends StatefulWidget {
  const SetupPage({required this.model, super.key});

  final AuthViewModel model;

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  // Built in initState, not lazily: dispose must never reach getIt (it may
  // already be reset when the tree is torn down).
  late final OnboardingViewModel _answers;
  var _step = SetupStep.verify;

  @override
  void initState() {
    super.initState();
    _answers = OnboardingViewModel(
      getIt<ProfileUseCases>(),
      getIt<BudgetUseCases>(),
      limits: getIt<AppLimitsSource>(),
      region: WidgetsBinding.instance.platformDispatcher.locale.countryCode,
    );
    // An Apple account's email is verified already (MOB-P6-006).
    if (widget.model.emailVerifiedAtSignUp) _step = SetupStep.goals;
    unawaited(_answers.load());
    getIt<SettingsViewModel>().beginOnboarding();
  }

  @override
  void dispose() {
    _answers.dispose();
    super.dispose();
  }

  void _go(SetupStep step) => setState(() => _step = step);

  void _back() => _go(SetupStep.goals);

  /// The questions are over (answered or left): record it and show Hoàn tất.
  void _toDone() {
    unawaited(_answers.saveCurrency());
    unawaited(getIt<SettingsViewModel>().completeOnboarding());
    _go(SetupStep.done);
  }

  /// The router still points at the tab the last account signed out from.
  void _openApp() {
    GoRouter.maybeOf(context)?.go('/home');
    widget.model.finishSetup();
  }

  Future<void> _saveBudget() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final saved = await _answers.saveBudget();
    if (!mounted) return;
    if (saved) return _toDone();
    showFreevaToast(context, message: S.of(context).meSaveError);
  }

  @override
  Widget build(BuildContext context) {
    final canGoBack = _step == SetupStep.budget;
    return PopScope(
      canPop: !canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && canGoBack && !_answers.saving) _back();
      },
      child: _step == SetupStep.verify
          ? VerifyEmailStep(
              model: widget.model,
              onDone: () => _go(SetupStep.goals),
            )
          : ConsentGate(child: _question()),
    );
  }

  Widget _question() => switch (_step) {
    SetupStep.verify || SetupStep.goals => GoalsStep(
      model: _answers,
      onNext: () {
        unawaited(_answers.saveGoals());
        _go(SetupStep.budget);
      },
      onSkip: () => _go(SetupStep.budget),
    ),
    SetupStep.budget => BudgetStep(
      model: _answers,
      onNext: _saveBudget,
      onSkip: _toDone,
      onBack: _back,
    ),
    SetupStep.done => DoneStep(onStart: _openApp),
  };
}
