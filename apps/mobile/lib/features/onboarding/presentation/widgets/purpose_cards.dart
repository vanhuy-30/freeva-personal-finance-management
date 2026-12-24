import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/check_mark.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../domain/onboarding_answers.dart';

String purposeLabel(S s, OnboardingGoal goal) => switch (goal) {
  OnboardingGoal.track => s.onbGoalTrack,
  OnboardingGoal.save => s.onbGoalSave,
  OnboardingGoal.debt => s.onbGoalDebt,
  OnboardingGoal.assets => s.onbGoalAssets,
};

/// The four purposes as cards, any number picked (boards ObGoals3, MePurpose).
class PurposeCards extends StatelessWidget {
  const PurposeCards({
    required this.selected,
    required this.onToggle,
    this.canPick,
    super.key,
  });

  final Iterable<OnboardingGoal> selected;
  final ValueChanged<OnboardingGoal> onToggle;

  /// Null when every card can be tapped.
  final bool Function(OnboardingGoal goal)? canPick;

  static IconData _icon(OnboardingGoal goal) => switch (goal) {
    OnboardingGoal.track => LucideIcons.arrowUpDown,
    OnboardingGoal.save => LucideIcons.piggyBank,
    OnboardingGoal.debt => LucideIcons.handCoins,
    OnboardingGoal.assets => LucideIcons.trendingUp,
  };

  /// Icon box fill and glyph. Picked cards put the glyph on a white box.
  static (Color, Color) _tint(FreevaColors c, OnboardingGoal goal) =>
      switch (goal) {
        OnboardingGoal.track => (c.roleMoneyBg, c.roleMoney),
        OnboardingGoal.save => (c.rolePlanBg, c.rolePlan),
        OnboardingGoal.debt => (c.roleMoneyBg, c.roleMoney),
        OnboardingGoal.assets => (c.roleInvestBg, c.roleInvest),
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, goal) in OnboardingGoal.values.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          _PurposeCard(
            title: purposeLabel(s, goal),
            icon: _icon(goal),
            tint: _tint(c, goal),
            selected: selected.contains(goal),
            enabled: canPick?.call(goal) ?? true,
            onTap: () => onToggle(goal),
          ),
        ],
      ],
    );
  }
}

/// Board card: 16 radius, 12/14 padding, 64 min height, 40 icon box r12, one
/// 15 line, 22 check at the end (filled when picked).
class _PurposeCard extends StatelessWidget {
  const _PurposeCard({
    required this.title,
    required this.icon,
    required this.tint,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final (Color, Color) tint;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(FreevaRadius.md);
    final card = AnimatedContainer(
      duration: FreevaMotion.fast,
      decoration: BoxDecoration(
        color: selected ? c.tintBlue : c.bgSurface,
        borderRadius: radius,
        border: Border.all(
          color: selected ? c.actionPrimary : c.borderDefault,
          width: selected ? FreevaBorder.selected : FreevaBorder.defaultValue,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        splashFactory: NoSplash.splashFactory,
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? c.bgSurface : tint.$1,
                    borderRadius: BorderRadius.circular(FreevaRadius.sm),
                  ),
                  child: Icon(icon, size: 20, color: tint.$2),
                ),
                const SizedBox(width: FreevaSpace.s3),
                Expanded(
                  child: Text(
                    title,
                    style: FreevaTypography.body.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: FreevaSpace.s3),
                _Check(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      checked: selected,
      enabled: enabled,
      child: PressScale(enabled: enabled, child: card),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: FreevaMotion.fast,
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? c.actionPrimary : null,
        border: selected
            ? null
            : Border.all(color: c.borderStrong, width: FreevaBorder.selected),
      ),
      child: selected
          ? CheckMark(size: 12, strokeWidth: 3.5, color: c.textOnAction)
          : null,
    );
  }
}
