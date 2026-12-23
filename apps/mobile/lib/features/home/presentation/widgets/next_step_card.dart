import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/balance_card.dart';
import '../../../../core/widgets/freeva_button_style.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../domain/first_run_checklist.dart';
import 'first_run_steps_sheet.dart';

/// Opens where [step] is done. [onReturn] runs when that screen closes.
Future<void> openChecklistStep(
  BuildContext context,
  ChecklistStep step, {
  VoidCallback? onReturn,
}) async {
  await context.push(switch (step) {
    ChecklistStep.wallet => '/setup/wallets',
    ChecklistStep.expense => '/record',
    ChecklistStep.budget => '/budgets',
    ChecklistStep.debt => '/me/debts/new',
    ChecklistStep.assets => '/me/investments/new',
    ChecklistStep.goal => '/me/goals/new',
    ChecklistStep.pin => '/me/security/pin-setup',
  });
  onReturn?.call();
}

/// MOB-P6-017: the one thing to set up next (boards ObHome, ObHomeBudget,
/// BHomePin), with one button. "Xem tất cả" lists every step, ✕ hides the card
/// for good. Without a wallet it stands in for the balance card and takes its
/// wash.
class NextStepCard extends StatelessWidget {
  const NextStepCard({
    required this.checklist,
    required this.onShowAll,
    this.onWalletAdded,
    this.onSkip,
    this.onHide,
    super.key,
  });

  final FirstRunChecklist checklist;
  final VoidCallback onShowAll;

  /// Called when the wallets screen opened from here closes.
  final VoidCallback? onWalletAdded;

  /// "Không có" on debts and assets, "Để sau" on the PIN.
  final ValueChanged<ChecklistStep>? onSkip;
  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    final step = checklist.next;
    if (step == null) return const SizedBox.shrink();
    final s = S.of(context);
    final c = context.colors;
    final onWash = checklist.replacesBalance;
    final (title, detail, action) = switch (step) {
      ChecklistStep.wallet => (s.nextStepWallet, null, s.checklistAddWallet),
      ChecklistStep.expense => (
        s.checklistExpense,
        s.nextStepExpenseHint,
        s.checklistRecordNow,
      ),
      ChecklistStep.budget => (s.checklistBudget, null, s.nextStepBudgetSet),
      ChecklistStep.debt => (s.checklistDebt, null, s.checklistRecordNow),
      ChecklistStep.assets => (s.checklistAssets, null, s.nextStepAssetsAdd),
      ChecklistStep.goal => (s.checklistGoal, null, s.nextStepGoalSet),
      ChecklistStep.pin => (
        s.checklistPin,
        s.nextStepPinHint,
        s.nextStepPinSet,
      ),
    };
    final skip = checklistSkipLabel(s, step);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Progress(checklist: checklist, onWash: onWash, onHide: onHide),
        const SizedBox(height: 14),
        Semantics(
          header: true,
          child: Text(
            title,
            style: onWash
                ? FreevaTypography.titleL.copyWith(
                    fontSize: 20,
                    height: 26 / 20,
                    letterSpacing: -0.3,
                    color: c.textPrimary,
                  )
                : FreevaTypography.titleL.copyWith(color: c.textPrimary),
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: FreevaSpace.s1),
          Text(
            detail,
            style: FreevaTypography.bodyM.copyWith(color: c.textSecondary),
          ),
        ],
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: FreevaSpace.s3,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: FreevaSpace.s1,
              children: [
                _ActionButton(
                  label: action,
                  onPressed: () => openChecklistStep(
                    context,
                    step,
                    onReturn: step == ChecklistStep.wallet
                        ? onWalletAdded
                        : null,
                  ),
                ),
                if (skip != null)
                  ChecklistSkipButton(
                    label: skip,
                    onPressed: () => onSkip?.call(step),
                  ),
              ],
            ),
            _AllStepsLink(label: s.nextStepAll, onPressed: onShowAll),
          ],
        ),
      ],
    );
    if (onWash) return WashSurface(child: content);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(FreevaComponent.cardRadius),
        boxShadow: FreevaElevation.raised,
      ),
      child: content,
    );
  }
}

/// "Đã xong 1/5", ✕, and one 6 high segment per step.
class _Progress extends StatelessWidget {
  const _Progress({
    required this.checklist,
    required this.onWash,
    required this.onHide,
  });

  final FirstRunChecklist checklist;
  final bool onWash;
  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final muted = onWash ? c.textOnWash : c.textSecondary;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 20),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 36),
                child: Text(
                  s.nextStepProgress(checklist.done, checklist.total),
                  style: FreevaTypography.bodyS.copyWith(
                    fontWeight: FontWeight.w500,
                    color: muted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < checklist.total; i++) ...[
                  if (i > 0) const SizedBox(width: FreevaSpace.s1),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: i < checklist.done
                            ? c.roleProgress
                            : onWash
                            ? c.textPrimary.withValues(alpha: .1)
                            : c.borderDivider,
                        borderRadius: BorderRadius.circular(FreevaRadius.full),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        // 44 touch area centred on the board's 36 one, out of the text flow.
        PositionedDirectional(
          top: -12,
          end: -14,
          child: _HideButton(
            label: s.checklistHide,
            color: muted,
            onPressed: onHide,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressScale(
    child: TextButton(
      onPressed: onPressed,
      style:
          freevaButtonStyle(
            context.colors,
            FreevaButtonVariant.primary,
            FreevaButtonSize.dialog,
          ).copyWith(
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: FreevaSpace.s6),
            ),
          ),
      child: Text(label, maxLines: 1),
    ),
  );
}

/// "Xem tất cả": 14/600 blue, 44 high.
class _AllStepsLink extends StatelessWidget {
  const _AllStepsLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style:
        freevaButtonStyle(
          context.colors,
          FreevaButtonVariant.link,
          FreevaButtonSize.s,
        ).copyWith(
          textStyle: WidgetStatePropertyAll(
            FreevaTypography.titleM.copyWith(fontSize: 14),
          ),
        ),
    child: Text(label),
  );
}

class _HideButton extends StatelessWidget {
  const _HideButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      container: true,
      button: true,
      label: label,
      child: InkResponse(
        onTap: onPressed,
        radius: 22,
        child: SizedBox.square(
          dimension: FreevaSize.touch,
          child: ExcludeSemantics(
            child: Icon(LucideIcons.x, size: FreevaSize.iconChip, color: color),
          ),
        ),
      ),
    ),
  );
}
