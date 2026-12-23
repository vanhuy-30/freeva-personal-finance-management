import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/check_mark.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_sheet.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../domain/first_run_checklist.dart';

/// How a step can be passed without doing it; null when it cannot.
String? checklistSkipLabel(S s, ChecklistStep step) => switch (step) {
  ChecklistStep.debt || ChecklistStep.assets => s.checklistNone,
  ChecklistStep.pin => s.checklistLater,
  _ => null,
};

/// "Xem tất cả" (board ObHomeSteps): every step, done ones struck through.
/// Returns the step to open. [checklist] is read again on every change of
/// [listenable], so passing a step ticks it in place; the sheet closes when
/// nothing is left.
Future<ChecklistStep?> showFirstRunSteps(
  BuildContext context, {
  required Listenable listenable,
  required FirstRunChecklist? Function() checklist,
  required ValueChanged<ChecklistStep> onSkip,
}) => showFreevaSheet<ChecklistStep>(
  context: context,
  builder: (context) => ListenableBuilder(
    listenable: listenable,
    builder: (context, _) {
      final current = checklist();
      if (current == null || !current.visible) return const _CloseSheet();
      return _Steps(checklist: current, onSkip: onSkip);
    },
  ),
);

class _CloseSheet extends StatefulWidget {
  const _CloseSheet();

  @override
  State<_CloseSheet> createState() => _CloseSheetState();
}

class _CloseSheetState extends State<_CloseSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _Steps extends StatelessWidget {
  const _Steps({required this.checklist, required this.onSkip});

  final FirstRunChecklist checklist;
  final ValueChanged<ChecklistStep> onSkip;

  static String _label(S s, ChecklistStep step) => switch (step) {
    ChecklistStep.wallet => s.checklistWallet,
    ChecklistStep.expense => s.checklistExpense,
    ChecklistStep.budget => s.checklistBudget,
    ChecklistStep.debt => s.checklistDebt,
    ChecklistStep.assets => s.checklistAssets,
    ChecklistStep.goal => s.checklistGoal,
    ChecklistStep.pin => s.checklistPin,
  };

  Widget _row(BuildContext context, S s, ChecklistStep step) {
    final done = checklist.isDone(step);
    void open() => Navigator.of(context).pop(step);
    final button = switch (step) {
      ChecklistStep.wallet => s.checklistAddWallet,
      // One blue button at a time: recording waits for a wallet.
      ChecklistStep.expense when checklist.walletDone => s.checklistRecordNow,
      _ => null,
    };
    final skip = checklistSkipLabel(s, step);
    final action = done
        ? null
        : button != null
        ? FreevaButton(
            label: button,
            size: FreevaButtonSize.compact,
            onPressed: open,
          )
        : skip != null
        ? ChecklistSkipButton(label: skip, onPressed: () => onSkip(step))
        : null;
    return _Item(
      label: _label(s, step),
      done: done,
      weight: FontWeight.w500,
      onTap: open,
      action: action,
      chevron: !done && action == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: FreevaSpace.s1),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    s.checklistTitle,
                    style: FreevaTypography.titleL.copyWith(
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
          for (final (i, step) in checklist.steps.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: c.listDivider),
            _row(context, s, step),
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
      enabled: tap != null,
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

/// "Để sau" / "Không có": grey 13/600 text, 36 high.
class ChecklistSkipButton extends StatelessWidget {
  const ChecklistSkipButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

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
