import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/check_mark.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../domain/first_run_checklist.dart';

/// "Bắt đầu nào n/total" with a progress bar: what is left to set up (boards
/// ObHome, ObHomeBudget). The first of wallet and expense not done carries
/// the button ("Thêm ví" opens "Ví của bạn", then "Ghi ngay"); the other rows
/// open where to do them. Debt and assets rows have "Không có", the PIN row
/// "Để sau", and ✕ hides the card for good.
class FirstRunCard extends StatelessWidget {
  const FirstRunCard({
    required this.checklist,
    this.onWalletAdded,
    this.onSkipPin,
    this.onSkipStep,
    this.onHide,
    super.key,
  });

  final FirstRunChecklist checklist;

  /// Called after a wallet was added from here (Overview reloads).
  final VoidCallback? onWalletAdded;

  /// "Để sau" on the PIN row.
  final VoidCallback? onSkipPin;

  /// "Không có" on the debt or assets row.
  final ValueChanged<ChecklistStep>? onSkipStep;

  /// ✕ in the corner.
  final VoidCallback? onHide;

  Future<void> _addWallets(BuildContext context) async {
    await context.push('/setup/wallets');
    onWalletAdded?.call();
  }

  Widget _row(BuildContext context, S s, ChecklistStep step) {
    final done = checklist.isDone(step);
    Widget none(VoidCallback? onPressed) =>
        _LaterButton(label: s.checklistNone, onPressed: onPressed);
    return switch (step) {
      ChecklistStep.wallet => _Item(
        label: s.checklistWallet,
        done: done,
        weight: FontWeight.w600,
        action: done
            ? null
            : FreevaButton(
                label: s.checklistAddWallet,
                size: FreevaButtonSize.compact,
                onPressed: () => _addWallets(context),
              ),
      ),
      ChecklistStep.expense => _Item(
        label: s.checklistExpense,
        done: done,
        weight: checklist.walletDone ? FontWeight.w600 : FontWeight.w500,
        onTap: () => context.push('/record'),
        chevron: !checklist.walletDone && !done,
        action: done || !checklist.walletDone
            ? null
            : FreevaButton(
                label: s.checklistRecordNow,
                size: FreevaButtonSize.compact,
                onPressed: () => context.push('/record'),
              ),
      ),
      ChecklistStep.debt => _Item(
        label: s.checklistDebt,
        done: done,
        weight: FontWeight.w500,
        onTap: () => context.push('/me/debts/new'),
        action: done ? null : none(() => onSkipStep?.call(step)),
      ),
      ChecklistStep.assets => _Item(
        label: s.checklistAssets,
        done: done,
        weight: FontWeight.w500,
        onTap: () => context.push('/me/investments/new'),
        action: done ? null : none(() => onSkipStep?.call(step)),
      ),
      ChecklistStep.budget => _Item(
        label: s.checklistBudget,
        done: done,
        weight: FontWeight.w500,
        onTap: () => context.push('/budgets'),
        chevron: !done,
      ),
      ChecklistStep.goal => _Item(
        label: s.checklistGoal,
        done: done,
        weight: FontWeight.w500,
        onTap: () => context.push('/me/goals/new'),
        chevron: !done,
      ),
      ChecklistStep.pin => _Item(
        label: s.checklistPin,
        done: done,
        weight: FontWeight.w500,
        onTap: () => context.push('/me/security/pin-setup'),
        action: done
            ? null
            : _LaterButton(label: s.checklistLater, onPressed: onSkipPin),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final items = [for (final step in checklist.steps) _row(context, s, step)];
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, FreevaSpace.s2),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(FreevaComponent.cardRadius),
        boxShadow: FreevaElevation.raised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    s.checklistTitle,
                    style: FreevaTypography.titleL.copyWith(
                      height: 1.2,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
              Text(
                s.onbProgress(checklist.done, checklist.total),
                style: FreevaTypography.bodyS.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: FreevaSpace.s1),
              _HideButton(label: s.checklistHide, onPressed: onHide),
            ],
          ),
          const SizedBox(height: FreevaSpace.s3),
          FreevaProgressBar(
            value: checklist.done / checklist.total,
            height: 6,
            color: c.roleProgress,
            trackColor: c.borderDivider,
          ),
          const SizedBox(height: 6),
          for (final (i, item) in items.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: c.listDivider),
            item,
          ],
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.done,
    required this.weight,
    this.onTap,
    this.action,
    this.chevron = false,
  });

  final String label;
  final bool done;

  /// Weight while not done (done rows are 400, struck through).
  final FontWeight weight;
  final VoidCallback? onTap;
  final Widget? action;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tap = done ? null : onTap;
    return Semantics(
      button: tap != null,
      checked: done,
      container: true,
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(FreevaRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: FreevaSize.touch),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: action == null ? FreevaSpace.s3 : FreevaSpace.s2,
            ),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? c.statusSuccessBg : Colors.transparent,
                      border: done
                          ? null
                          : Border.all(
                              color: c.borderStrong,
                              width: FreevaBorder.selected,
                            ),
                    ),
                    child: done
                        ? CheckMark(
                            color: c.statusSuccess,
                            size: 13,
                            strokeWidth: 3,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: FreevaSpace.s3),
                Expanded(
                  child: Text(
                    label,
                    style: FreevaTypography.body.copyWith(
                      fontWeight: done ? FontWeight.w400 : weight,
                      height: 1.2,
                      color: done ? c.textSecondary : c.textPrimary,
                      decoration: done ? TextDecoration.lineThrough : null,
                      decorationColor: c.textSecondary,
                    ),
                  ),
                ),
                if (action != null) ...[
                  const SizedBox(width: FreevaSpace.s3),
                  action!,
                ],
                if (chevron) ...[
                  const SizedBox(width: FreevaSpace.s3),
                  ExcludeSemantics(
                    child: Icon(
                      LucideIcons.chevronRight,
                      size: FreevaSize.iconChip,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Để sau": grey 13/600 text, 36 high (board ObHome).
class _LaterButton extends StatelessWidget {
  const _LaterButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, FreevaSize.buttonCompact),
        padding: const EdgeInsets.symmetric(horizontal: FreevaSpace.s3),
        tapTargetSize: MaterialTapTargetSize.padded,
        foregroundColor: c.textSecondary,
        shape: const StadiumBorder(),
        textStyle: FreevaTypography.bodyS.copyWith(fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
  }
}

/// ✕ in the card's corner: 32 glyph area, 44 touch area, no fill.
class _HideButton extends StatelessWidget {
  const _HideButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: InkResponse(
          onTap: onPressed,
          radius: 22,
          child: SizedBox(
            width: FreevaSize.touch,
            height: FreevaSize.touch,
            child: ExcludeSemantics(
              child: Icon(
                LucideIcons.x,
                size: FreevaSize.iconChip,
                color: c.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
