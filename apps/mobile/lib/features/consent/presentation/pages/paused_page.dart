import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../widgets/account_exit.dart';
import '../widgets/consent_parts.dart';

/// V · 6 "Freeva đang tạm dừng": shown in place of every screen while core
/// consent is withdrawn. Data is kept and not used. Ways out: allow again,
/// export, sign out, delete the account.
class PausedPage extends StatelessWidget {
  const PausedPage({required this.onAllowAgain, super.key});
  final VoidCallback onAllowAgain;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BigIconTile(icon: LucideIcons.circlePause),
              const SizedBox(height: 20),
              Semantics(
                header: true,
                child: Text(
                  s.pausedTitle,
                  style: FreevaTypography.titleXl.copyWith(
                    color: c.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.pausedBody,
                style: FreevaTypography.body.copyWith(color: c.textSecondary),
              ),
              const Spacer(),
              FreevaButton(
                label: s.pausedAllowAgain,
                variant: FreevaButtonVariant.ink,
                size: FreevaButtonSize.l,
                expand: true,
                onPressed: onAllowAgain,
              ),
              const SizedBox(height: 8),
              FreevaButton(
                label: s.pausedExport,
                variant: FreevaButtonVariant.secondary,
                size: FreevaButtonSize.l,
                expand: true,
                onPressed: () => context.push('/me/export'),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  QuietTextAction(label: s.consentSignOut, onTap: signOut),
                  DangerTextAction(
                    label: s.consentDeleteAccount,
                    onTap: () => confirmDeleteAccount(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
