import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../viewmodels/onboarding_view_model.dart';
import 'onboarding_frame.dart';
import 'purpose_cards.dart';

/// Screen 1 (board ObGoals3): what Freeva should help with, as many as the
/// person likes.
class GoalsStep extends StatelessWidget {
  const GoalsStep({
    required this.model,
    required this.onNext,
    required this.onSkip,
    super.key,
  });

  final OnboardingViewModel model;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) => OnboardingFrame(
        step: 1,
        title: s.onbGoalsTitle,
        onSkip: onSkip,
        onNext: onNext,
        children: [
          const SizedBox(height: FreevaSpace.s2),
          Text(
            s.onbGoalsIntro,
            style: FreevaTypography.body.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: FreevaSpace.s6),
          PurposeCards(
            selected: model.goals,
            canPick: model.canPickGoal,
            onToggle: model.toggleGoal,
          ),
        ],
      ),
    );
  }
}
