import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button_style.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/press_scale.dart';

/// Load failed and nothing is saved yet: replaces the balance card. Centred
/// alert tile, title, reassurance and "Thử lại". With no network ([offline])
/// it is calm instead of an alert and says recording still works, with how
/// many changes ([pending]) wait to be sent.
class BalanceErrorCard extends StatelessWidget {
  const BalanceErrorCard({
    required this.onRetry,
    this.offline = false,
    this.pending = 0,
    super.key,
  });

  final VoidCallback onRetry;
  final bool offline;
  final int pending;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      child: FreevaCard(
        padding: const EdgeInsets.symmetric(
          horizontal: FreevaSpace.s5,
          vertical: FreevaSpace.s6,
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: offline ? c.statusInfoBg : c.statusDangerBg,
                borderRadius: BorderRadius.circular(FreevaRadius.md),
              ),
              child: Icon(
                offline ? LucideIcons.cloudOff : LucideIcons.circleAlert,
                size: 24,
                color: offline ? c.statusInfo : c.statusDanger,
              ),
            ),
            const SizedBox(height: FreevaSpace.s3),
            Text(
              offline ? s.offlineNoticeTitle : s.homeErrorTitle,
              textAlign: TextAlign.center,
              style: FreevaTypography.titleL.copyWith(
                height: 1.2,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              offline ? s.offlineNoticeBody : s.homeErrorBody,
              textAlign: TextAlign.center,
              style: FreevaTypography.bodyM.copyWith(
                height: 1.2,
                color: c.textSecondary,
              ),
            ),
            if (offline && pending > 0) ...[
              const SizedBox(height: 6),
              Text(
                s.offlinePendingCount(pending),
                textAlign: TextAlign.center,
                style: FreevaTypography.label.copyWith(color: c.textSecondary),
              ),
            ],
            const SizedBox(height: FreevaSpace.s4),
            // Secondary, 44 high, padding 20, 15/600 (as in EmptyState).
            PressScale(
              child: TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(
                  LucideIcons.rotateCw,
                  size: FreevaSize.iconChip,
                ),
                label: Text(s.commonRetry),
                style:
                    freevaButtonStyle(
                      c,
                      FreevaButtonVariant.secondary,
                      FreevaButtonSize.s,
                    ).copyWith(
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: FreevaSpace.s5),
                      ),
                      textStyle: const WidgetStatePropertyAll(
                        FreevaTypography.titleM,
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
