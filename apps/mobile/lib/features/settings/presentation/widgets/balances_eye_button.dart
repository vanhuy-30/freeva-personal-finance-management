import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_icon_button.dart';
import '../viewmodels/settings_view_model.dart';
import 'balances_hidden_builder.dart';

/// The "ẩn số dư" eye. Every screen that shows a balance, debt, investment or
/// income figure offers it, so hidden figures can be read where they are.
class BalancesEyeButton extends StatelessWidget {
  const BalancesEyeButton({this.kind = FreevaIconButtonKind.bar, super.key});

  final FreevaIconButtonKind kind;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return BalancesHiddenBuilder(
      builder: (context, hidden) => FreevaIconButton(
        kind: kind,
        icon: hidden ? LucideIcons.eyeOff : LucideIcons.eye,
        iconSize: kind == FreevaIconButtonKind.bar ? FreevaSize.iconSm : null,
        label: hidden ? s.balanceShow : s.balanceHide,
        // Not registered in some widget tests.
        onPressed: () {
          if (getIt.isRegistered<SettingsViewModel>()) {
            getIt<SettingsViewModel>().setBalancesHidden(!hidden);
          }
        },
      ),
    );
  }
}

/// A total figure with the eye right after it. [child] shrinks to leave room.
class AmountWithEye extends StatelessWidget {
  const AmountWithEye({
    required this.child,
    this.kind = FreevaIconButtonKind.subtle,
    super.key,
  });

  final Widget child;
  final FreevaIconButtonKind kind;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: child,
        ),
      ),
      const SizedBox(width: FreevaSpace.s1),
      BalancesEyeButton(kind: kind),
    ],
  );
}

/// The eye in the top end corner of a card whose figures sit in a grid. The
/// card keeps its size; leave [BalancesEyeCorner.room] beside its first line.
class BalancesEyeCorner extends StatelessWidget {
  const BalancesEyeCorner({required this.child, super.key});

  static const double room = FreevaSize.iconButtonS;

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      child,
      const PositionedDirectional(
        top: 0,
        end: 0,
        child: BalancesEyeButton(kind: FreevaIconButtonKind.subtle),
      ),
    ],
  );
}
