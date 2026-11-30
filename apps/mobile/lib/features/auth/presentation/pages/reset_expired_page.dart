import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../viewmodels/auth_view_model.dart';
import '../widgets/auth_scaffold.dart';

/// Link đã hết hạn (A2 · 8b): opened from a reset link whose token is gone,
/// used or replaced. Said at once, before any password is typed.
class ResetExpiredPage extends StatelessWidget {
  const ResetExpiredPage({required this.model, super.key});

  final AuthViewModel model;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return AuthScaffold(
      onBack: () => model.goTo(AuthStep.login),
      backIcon: LucideIcons.x,
      backLabel: s.commonClose,
      narrow: true,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FreevaButton(
            label: s.authRequestNewLink,
            size: FreevaButtonSize.l,
            expand: true,
            onPressed: () => model.goTo(AuthStep.forgot),
          ),
          const SizedBox(height: FreevaSpace.s2),
          FreevaButton(
            label: s.authBackToLogin,
            variant: FreevaButtonVariant.text,
            expand: true,
            onPressed: () => model.goTo(AuthStep.login),
          ),
        ],
      ),
      children: [
        const SizedBox(height: 120),
        Semantics(
          liveRegion: true,
          container: true,
          child: Column(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: c.statusWarningBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    LucideIcons.clock,
                    size: 34,
                    color: c.statusWarning,
                  ),
                ),
              ),
              const SizedBox(height: FreevaSpace.s5),
              Text(
                s.authLinkExpiredTitle,
                textAlign: TextAlign.center,
                style: FreevaTypography.titleXl.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: FreevaSpace.s2),
              Text(
                s.authLinkExpiredBody,
                textAlign: TextAlign.center,
                style: FreevaTypography.body.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
