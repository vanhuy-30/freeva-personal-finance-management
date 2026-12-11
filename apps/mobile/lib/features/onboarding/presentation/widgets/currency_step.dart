import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../profile/presentation/widgets/currency_list.dart';
import '../viewmodels/onboarding_view_model.dart';
import 'onboarding_frame.dart';

/// Question 2 (board ObCurrency, MOB-P6-005): the account currency, with
/// the server default picked. Income bands and the saving amount follow it.
class CurrencyStep extends StatelessWidget {
  const CurrencyStep({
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
        step: 2,
        title: s.onbCurrencyTitle,
        skipLabel: s.authLaterLink,
        onSkip: onSkip,
        onNext: onNext,
        children: [
          const SizedBox(height: FreevaSpace.s2),
          Text(
            s.onbCurrencySub,
            style: FreevaTypography.body.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: FreevaSpace.s6),
          CurrencyList(
            items: model.currencies,
            selected: model.currency,
            onPick: model.pickCurrency,
          ),
        ],
      ),
    );
  }
}
